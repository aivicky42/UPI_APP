import 'package:flutter_test/flutter_test.dart';
import 'package:upi_payment_lab/src/app.dart';

void main() {
  testWidgets('shows all primary navigation sections', (tester) async {
    await tester.pumpWidget(const UpiPaymentLabApp());

    expect(find.text('Experiments'), findsWidgets);
    expect(find.text('UPI Intent'), findsOneWidget);
    expect(find.text('Coming soon'), findsWidgets);
  });
}
