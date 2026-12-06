import 'package:flutter_test/flutter_test.dart';
import 'package:shagunly/services/payment_mock.dart';

void main() {
  test('pay returns mock reference for positive amount', () async {
    final payments = MockPaymentService(delay: Duration.zero);
    final ref = await payments.pay(amount: 100, itemTitle: 'Mixer');
    expect(ref, startsWith('mock_'));
  });

  test('pay rejects non-positive amount', () async {
    final payments = MockPaymentService(delay: Duration.zero);
    expect(
      () => payments.pay(amount: 0, itemTitle: 'Mixer'),
      throwsA(isA<ArgumentError>()),
    );
  });
}
