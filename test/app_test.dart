import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:upi_payment_lab/src/app.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
        appName: 'UPI Payment Lab',
        packageName: 'com.vignesh.upipaymentlab',
        version: '0.1.1',
        buildNumber: '2',
        buildSignature: '');
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets(
      'phone shows package version and retrieves saved text after reopening',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> tap(String label) async {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const UpiPaymentLabApp());
    await tester.pumpAndSettle();
    expect(find.text('Version 0.1.1 (build 2)'), findsOneWidget);
    await tap('Local storage test');
    await tap('Load');
    expect(find.text('No saved value yet.'), findsOneWidget);
    await tap('Save');
    expect(find.text('Enter a test value first.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Lab 02 ✓');
    await tap('Save');
    expect(find.text('Saved on this device.'), findsOneWidget);
    await tap('Close');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const UpiPaymentLabApp());
    await tester.pumpAndSettle();
    await tap('Local storage test');
    expect(find.text('Lab 02 ✓'), findsNothing);
    await tap('Load');
    expect(find.text('Lab 02 ✓'), findsOneWidget);
    await tap('Close');
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tap('About & Updates');
    expect(find.text('Version 0.1.1 (build 2)'), findsOneWidget);
  });

  testWidgets('shows all primary navigation sections', (tester) async {
    await tester.pumpWidget(const UpiPaymentLabApp());

    expect(find.text('Experiments'), findsWidgets);
    expect(find.text('UPI Intent'), findsOneWidget);
    expect(find.text('Coming soon'), findsWidgets);
  });
}
