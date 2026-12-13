import 'dart:math';

String newReference() =>
    'LAB${DateTime.now().millisecondsSinceEpoch}${Random.secure().nextInt(100000).toString().padLeft(5, '0')}';

enum Outcome {
  success('Success'),
  failure('Failure'),
  pending('Pending'),
  cancelled('Cancelled'),
  unavailable('App unavailable'),
  unknown('Unknown'),
  blocked('Launch blocked');

  const Outcome(this.label);
  final String label;
}

class PaymentRequest {
  PaymentRequest._(this.vpa, this.name, this.paise, this.reference, this.note,
      this.merchantCode);
  final String vpa, name, reference, note, merchantCode;
  final int paise;
  String get amount =>
      '${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}';

  static String? validate(int index, String input) {
    final value = input.trim();
    if (RegExp(r'[\x00-\x1f\x7f\u200b-\u200f\u202a-\u202e\u2066-\u2069]')
        .hasMatch(input)) {
      return 'Remove hidden or control characters';
    }
    switch (index) {
      case 0:
        if (!RegExp(
                r'^[a-zA-Z0-9][a-zA-Z0-9._-]{1,99}@[a-zA-Z0-9][a-zA-Z0-9.-]{1,63}$')
            .hasMatch(value)) {
          return 'Enter a UPI ID such as name@bank';
        }
      case 1:
        if (value.isEmpty || value.length > 80) {
          return 'Enter a name up to 80 characters';
        }
      case 2:
        if (!RegExp(r'^[0-9]{1,9}(\.[0-9]{1,2})?$').hasMatch(value) ||
            _paise(value) < 1) {
          return 'Enter a positive INR amount with up to two decimals';
        }
      case 3:
        if (!RegExp(r'^[a-zA-Z0-9]{1,35}$').hasMatch(value)) {
          return 'Use 1–35 letters or digits';
        }
      case 4:
        if (value.length > 80) return 'Use up to 80 characters';
      case 5:
        if (value.isNotEmpty && !RegExp(r'^[0-9]{4}$').hasMatch(value)) {
          return 'Enter your assigned four-digit code or leave blank';
        }
    }
    return null;
  }

  static int _paise(String amount) {
    final parts = amount.split('.');
    return int.parse(parts.first) * 100 +
        (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0')));
  }

  factory PaymentRequest.parse(List<String> fields) {
    if (fields.length != 6 ||
        fields.asMap().entries.any((e) => validate(e.key, e.value) != null)) {
      throw const FormatException('Invalid payment fields');
    }
    final f = fields.map((s) => s.trim()).toList();
    return PaymentRequest._(f[0], f[1], _paise(f[2]), f[3], f[4], f[5]);
  }

  Map<String, String> get fields => {
        'pa': vpa,
        'pn': name,
        if (merchantCode.isNotEmpty) 'mc': merchantCode,
        'tr': reference,
        if (note.isNotEmpty) 'tn': note,
        'am': amount,
        'cu': 'INR'
      };
  String get uri =>
      'upi://pay?${fields.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';
}

class IntentReport {
  const IntentReport(this.outcome,
      {this.raw = '', this.fields = const {}, this.code, this.warning});
  final Outcome outcome;
  final String raw;
  final Map<String, String> fields;
  final int? code;
  final String? warning;

  factory IntentReport.parse(PaymentRequest request, int code, String raw) {
    final fields = <String, String>{};
    IntentReport unknown(String why) => IntentReport(Outcome.unknown,
        code: code, raw: raw, fields: fields, warning: why);
    if (raw.trim().isEmpty) {
      return IntentReport(code == 0 ? Outcome.cancelled : Outcome.unknown,
          code: code,
          warning: 'No response payload. Check your bank before retrying.');
    }
    try {
      final query = raw.contains('://') && raw.contains('?')
          ? raw.substring(raw.indexOf('?') + 1)
          : raw;
      for (final pair in query.split('&')) {
        final split = pair.indexOf('=');
        if (split < 1) continue;
        final key = Uri.decodeQueryComponent(pair.substring(0, split))
            .trim()
            .toLowerCase();
        if (fields.containsKey(key)) {
          return unknown('Duplicate response field.');
        }
        fields[key] =
            Uri.decodeQueryComponent(pair.substring(split + 1)).trim();
      }
    } on FormatException {
      return unknown('Malformed response encoding.');
    } on ArgumentError {
      return unknown('Malformed response encoding.');
    }
    for (final key in ['txnref', 'tr']) {
      if (fields.containsKey(key) && fields[key] != request.reference) {
        return unknown('Transaction reference mismatch.');
      }
    }
    if (fields.containsKey('pa') &&
        fields['pa']!.toLowerCase() != request.vpa.toLowerCase()) {
      return unknown('Receiver mismatch.');
    }
    for (final key in ['am', 'amount']) {
      if (fields.containsKey(key) &&
          (PaymentRequest.validate(2, fields[key]!) != null ||
              PaymentRequest._paise(fields[key]!) != request.paise)) {
        return unknown('Amount mismatch.');
      }
    }
    if (fields.containsKey('cu') && fields['cu'] != 'INR') {
      return unknown('Currency mismatch.');
    }
    final outcome = switch (fields['status']?.toUpperCase()) {
      'SUCCESS' => Outcome.success,
      'FAILURE' || 'FAILED' || 'FAIL' => Outcome.failure,
      'PENDING' || 'SUBMITTED' || 'PROCESSING' => Outcome.pending,
      'CANCELLED' || 'CANCELED' || 'CANCEL' => Outcome.cancelled,
      _ => Outcome.unknown,
    };
    if (outcome == Outcome.success &&
        (code != -1 ||
            (fields['responsecode'] != null &&
                fields['responsecode'] != '00'))) {
      return unknown('Conflicting result signals.');
    }
    return IntentReport(outcome, code: code, raw: raw, fields: fields);
  }

  factory IntentReport.simulate(PaymentRequest request, Outcome outcome) {
    if (outcome == Outcome.unavailable) {
      return const IntentReport(Outcome.unavailable);
    }
    if (outcome == Outcome.cancelled) return IntentReport.parse(request, 0, '');
    return IntentReport.parse(
        request,
        -1,
        'Status=${outcome.name.toUpperCase()}&txnRef=${request.reference}&txnId=DEMO001&responseCode=${outcome == Outcome.success ? '00' : outcome == Outcome.pending ? 'PENDING' : 'FAIL'}');
  }
}

// Only redacted summaries survive navigation. No payment payload is logged or persisted.
class SessionEvent {
  SessionEvent(this.simulated, this.outcome, this.stages)
      : time = DateTime.now();
  final bool simulated;
  final Outcome outcome;
  final DateTime time;
  final List<String> stages;
}
