import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:upi_payment_lab/src/features/updates/release_update_service.dart';
import 'package:upi_payment_lab/src/features/updates/update_panel.dart';

void main() {
  const bytes = [1, 2, 3];
  MockClient feed(
      {String signer = certificate,
      List<int> download = bytes,
      int status = 200}) {
    final metadata = utf8.encode(jsonEncode({
      'versionName': '0.1.3',
      'versionCode': 4,
      'tag': 'v0.1.3',
      'certificateSha256': signer
    }));
    Map<String, Object> asset(String name, List<int> data) => {
          'name': name,
          'browser_download_url':
              'https://github.com/$repository/releases/download/v0.1.3/$name',
          'size': data.length,
          'digest': 'sha256:${sha256.convert(data)}'
        };
    return MockClient((request) async {
      if (request.url.path.endsWith('/latest')) {
        return http.Response(
            jsonEncode({
              'draft': false,
              'prerelease': false,
              'tag_name': 'v0.1.3',
              'body': 'Upgrade test',
              'assets': [
                asset('release-metadata.json', metadata),
                asset('app-release.apk', bytes)
              ]
            }),
            status);
      }
      if (request.url.path.endsWith('json')) {
        return http.Response.bytes(metadata, 200);
      }
      return http.Response.bytes(download, 200);
    });
  }

  test('only offers a higher Android build', () async {
    final service = ReleaseUpdateService(feed());
    expect((await service.check(3))?.code, 4);
    expect(await service.check(4), isNull);
    expect(await service.check(5), isNull);
  });
  test('rejects a mismatched certificate and handles rate limits', () async {
    for (final client in [feed(signer: 'other'), feed(status: 429)]) {
      await expectLater(
          ReleaseUpdateService(client).check(3), throwsA(isA<UpdateFailure>()));
    }
  });
  test(
      'rejects corrupt, oversized and truncated downloads before replacing an APK',
      () async {
    final dir = await Directory.systemTemp.createTemp();
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/verified.apk');
    final service = ReleaseUpdateService(feed());
    final apk = (await service.check(3))!.apk;
    await service.download(apk, file, (_) {});
    for (final bad in [
      [1, 2, 4],
      [1, 2, 3, 4],
      [1]
    ]) {
      await expectLater(
          ReleaseUpdateService(feed(download: bad)).download(apk, file, (_) {}),
          throwsA(isA<UpdateFailure>()));
      expect(await file.readAsBytes(), bytes);
      expect(dir.listSync(), hasLength(1));
    }
  });
  testWidgets('check displays notes and waits for the user before downloading',
      (tester) async {
    PackageInfo.setMockInitialValues(
        appName: 'Lab',
        packageName: 'com.vignesh.upipaymentlab',
        version: '0.1.2',
        buildNumber: '3',
        buildSignature: '');
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: UpdatePanel(createClient: () => feed()))));
    await tester.runAsync(() async {
      await tester.tap(find.text('Check for updates'));
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pumpAndSettle();
    expect(find.text('Upgrade test'), findsOneWidget);
    expect(find.textContaining('Download APK'), findsOneWidget);
    expect(find.text('Install'), findsNothing);
  });
}
