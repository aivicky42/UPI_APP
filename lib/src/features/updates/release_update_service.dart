import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

const repository = 'aivicky42/UPI_APP';
const certificate =
    '183B691269CD0427F74341AC39723D5F63671CABF79334DE3C0A4F94981FBC1E';

class UpdateFailure implements Exception {
  const UpdateFailure(this.message);
  final String message;
}

class Release {
  const Release(this.version, this.code, this.notes, this.apk);
  final String version;
  final int code;
  final String notes;
  final Asset apk;
}

const invalid = UpdateFailure(
    'Release data is incomplete or incompatible. Try again later.');
const corrupt =
    UpdateFailure('Download verification failed. Please download again.');

class Asset {
  Asset(this.url, this.size, this.hash);
  final Uri url;
  final int size;
  final String hash;

  factory Asset.read(List assets, String tag, String name, int limit) {
    final item = assets.where((a) => a['name'] == name).singleOrNull;
    final uri =
        Uri.https('github.com', '/$repository/releases/download/$tag/$name');
    final digest = item?['digest'];
    final size = item?['size'];
    if (item?['browser_download_url'] != uri.toString() ||
        size is! int ||
        size <= 0 ||
        size > limit ||
        digest is! String ||
        !RegExp(r'^sha256:[0-9a-f]{64}$').hasMatch(digest)) {
      throw invalid;
    }
    return Asset(uri, size, digest.substring(7));
  }
}

class ReleaseUpdateService {
  ReleaseUpdateService(this.client);
  final http.Client client;
  static const timeout = Duration(seconds: 30);

  Future<Stream<List<int>>> _request(Uri uri, int limit) async {
    for (var i = 0; i < 5; i++) {
      final request = http.Request('GET', uri)..followRedirects = false;
      request.headers['User-Agent'] = 'UPI-Payment-Lab';
      final response = await client.send(request).timeout(timeout);
      if (response.isRedirect) {
        final location = response.headers['location'];
        await response.stream.listen(null).cancel();
        if (location == null) throw invalid;
        uri = uri.resolve(location);
        if (uri.scheme != 'https' ||
            uri.userInfo.isNotEmpty ||
            uri.port != 443 ||
            !{
              'release-assets.githubusercontent.com',
              'objects.githubusercontent.com',
              'github.com'
            }.contains(uri.host)) {
          throw invalid;
        }
        continue;
      }
      if (response.statusCode == 403 || response.statusCode == 429) {
        throw const UpdateFailure(
            'GitHub is limiting requests. Try again later.');
      }
      if (response.statusCode != 200) {
        throw const UpdateFailure(
            'Could not reach the release. Check your connection and retry.');
      }
      var count = 0;
      return response.stream.timeout(timeout).map((chunk) {
        count += chunk.length;
        if (count > limit) throw corrupt;
        return chunk;
      });
    }
    throw invalid;
  }

  Future<Map<String, dynamic>> _json(Uri uri, int limit, [Asset? asset]) async {
    final bytes = <int>[];
    await for (final part in await _request(uri, limit)) {
      bytes.addAll(part);
    }
    if (asset != null &&
        (bytes.length != asset.size ||
            sha256.convert(bytes).toString() != asset.hash)) {
      throw corrupt;
    }
    final data = jsonDecode(utf8.decode(bytes));
    if (data is! Map<String, dynamic>) throw invalid;
    return data;
  }

  Future<Release?> check(int installed) async {
    final response = await _json(
        Uri.https('api.github.com', '/repos/$repository/releases/latest'),
        1024 * 1024);
    final tag = response['tag_name'];
    final assets = response['assets'];
    if (response['draft'] != false ||
        response['prerelease'] != false ||
        tag is! String ||
        !RegExp(r'^v[0-9]+\.[0-9]+\.[0-9]+$').hasMatch(tag) ||
        assets is! List) {
      throw invalid;
    }
    final meta = Asset.read(assets, tag, 'release-metadata.json', 16384);
    final data = await _json(meta.url, meta.size, meta);
    final code = data['versionCode'];
    if (data['tag'] != tag ||
        data['versionName'] != tag.substring(1) ||
        data['certificateSha256'] != certificate ||
        code is! int ||
        code < 1 ||
        code > 2100000000) {
      throw invalid;
    }
    if (code <= installed) return null;
    final notes = (response['body'] as String?)?.trim() ?? '';
    return Release(tag.substring(1), code, notes,
        Asset.read(assets, tag, 'app-release.apk', 200 * 1024 * 1024));
  }

  Future<void> download(
      Asset apk, File file, void Function(double) progress) async {
    final temp = File('${file.path}.part');
    try {
      var received = 0;
      final stream = await _request(apk.url, apk.size);
      await file.parent.create(recursive: true);
      await stream.map((chunk) {
        received += chunk.length;
        progress(received / apk.size);
        return chunk;
      }).pipe(temp.openWrite());
      await verify(apk, temp);
      await temp.rename(file.path);
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }

  Future<void> verify(Asset apk, File file) async {
    if (!await file.exists() ||
        await file.length() != apk.size ||
        (await sha256.bind(file.openRead()).first).toString() != apk.hash) {
      throw corrupt;
    }
  }
}
