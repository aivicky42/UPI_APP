import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upi_payment_lab/src/features/upi/upi.dart';
import 'package:upi_payment_lab/src/features/upi/upi_page.dart';

void main() {
  final inputs = [
    'shop@bank',
    'A & B',
    '0012.3',
    'Ref7',
    'Tea + பால் &am=100',
    ''
  ];
  final request = PaymentRequest.parse(inputs);
  test(
      'exact paise and single encoded values, including Tamil and reserved characters',
      () {
    expect(request.paise, 1230);
    expect(request.amount, '12.30');
    expect(request.uri, startsWith('upi://pay?pa=shop%40bank&pn=A%20%26%20B'));
    expect(Uri.parse(request.uri).queryParameters, request.fields);
    expect(Uri.parse(request.uri).queryParametersAll['am'], ['12.30']);
    expect(PaymentRequest.parse([...inputs]..[2] = '0.01').paise, 1);
  });
  test('invalid payment fields fail before dispatch', () {
    for (final bad in [
      '0',
      '0.00',
      '-5',
      '1.001',
      '1e3',
      'NaN',
      '1,00',
      '1000000000'
    ]) {
      expect(PaymentRequest.validate(2, bad), isNotNull);
    }
    expect(PaymentRequest.validate(0, 'aaa@bank&pa=x'), isNotNull);
    expect(PaymentRequest.validate(1, 'test\u202e'), isNotNull);
    expect(PaymentRequest.validate(3, 'a/b'), isNotNull);
    expect(PaymentRequest.validate(5, 'abc'), isNotNull);
  });
  test('recognizes untrusted callbacks and cancellation', () {
    IntentReport parse(String s) => IntentReport.parse(request, -1, s);
    expect(parse('sTaTus=SuCcEsS&txnRef=Ref7&responseCode=00').outcome,
        Outcome.success);
    expect(parse('Status=SUBMITTED').outcome, Outcome.pending);
    expect(parse('Status=FAILED').outcome, Outcome.failure);
    expect(parse('Status=CANCELED').outcome, Outcome.cancelled);
    expect(IntentReport.parse(request, 0, '').outcome, Outcome.cancelled);
    expect(IntentReport.parse(request, 0, 'Status=SUCCESS').outcome,
        Outcome.unknown);
    for (final suffix in [
      'txnRef=other',
      'AM=10',
      'cu=USD',
      'pa=x@y',
      'status=FAILURE',
      'responseCode=91',
      'note=%Z1'
    ]) {
      expect(parse('Status=SUCCESS&$suffix').outcome, Outcome.unknown);
    }
    expect(parse('responseCode=00').outcome, Outcome.unknown);
    for (final outcome in Outcome.values.take(5)) {
      expect(IntentReport.simulate(request, outcome).outcome, outcome);
    }
  });
  const channel = MethodChannel('upi_lab/intent');
  late Map<String, dynamic> reply;
  late List<MethodCall> calls;
  late List<SessionEvent> events;
  late List<Map<String, String>> apps;
  setUp(() {
    reply = {'code': -1, 'raw': 'Status=SUCCESS&txnId=ABC'};
    events = [];
    calls = [];
    apps = [
      {'package': 'test.app', 'label': 'Test handler'}
    ];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'apps') return apps;
      return reply;
    });
  });
  tearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, null));
  Future<void> tap(WidgetTester t, String label) async {
    final target = find.text(label).last;
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  Future<void> start(WidgetTester t, {bool live = false}) async {
    await t.pumpWidget(MaterialApp(home: UpiPage(onEvent: events.add)));
    if (live) {
      await tap(t, 'Real payment');
      for (var i = 0; i < inputs.length; i++) {
        await t.enterText(find.byType(TextFormField).at(i), inputs[i]);
      }
    } else {
      await tap(t, 'Use sample data');
    }
    await tap(t, live ? 'Make payment' : 'Review request');
  }

  testWidgets('simulates without querying or launching real apps', (t) async {
    await start(t);
    await tap(t, 'Run simulation');
    expect(find.text('Simulation · Success'), findsOneWidget);
    expect(find.text('Unverified'), findsOneWidget);
    expect(events.single.simulated, isTrue);
    expect(calls, isEmpty);
  });
  testWidgets(
      'Make payment lists apps, then one tap opens the selected package with the reviewed amount',
      (t) async {
    t.view.physicalSize = const Size(360, 740);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    apps.add({'label': 'Second UPI app', 'package': 'second.app'});
    await start(t, live: true);
    expect(calls.single.method, 'apps');
    expect(calls.single.arguments['uri'], request.uri);
    expect(find.text('Choose a UPI app'), findsOneWidget);
    expect(find.text('₹12.30'), findsOneWidget);
    expect(find.text('Test handler'), findsOneWidget);
    await tap(t, 'Second UPI app');
    expect(calls.map((c) => c.method), ['apps', 'launch']);
    expect(calls.last.arguments['package'], 'second.app');
    expect(calls.last.arguments['confirmed'], true);
    expect(calls.last.arguments['uri'], request.uri);
    expect(find.text('Client result · Success'), findsOneWidget);
    expect(find.text('Unverified'), findsOneWidget);
    expect(find.text('Status=SUCCESS&txnId=ABC'), findsOneWidget);
    expect(find.text('Make payment'), findsNothing);
  });
  testWidgets(
      'cancelling the chooser never hands off and a missing response stays unverified',
      (t) async {
    reply = {'code': 0, 'raw': ''};
    await start(t, live: true);
    await tap(t, 'Cancel');
    expect(calls, hasLength(1));
    expect(events.single.outcome, Outcome.cancelled);
    await tap(t, 'Make payment');
    await tap(t, 'Test handler');
    expect(calls.map((c) => c.method), ['apps', 'apps', 'launch']);
    expect(find.text('No raw response'), findsOneWidget);
    expect(find.text('Unverified'), findsOneWidget);
  });
  testWidgets('missing handler never launches', (t) async {
    apps = [];
    await start(t, live: true);
    expect(events.single.outcome, Outcome.unavailable);
    expect(calls.single.method, 'apps');
  });
}
