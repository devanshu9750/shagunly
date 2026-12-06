import 'package:uuid/uuid.dart';

/// Mock payment gateway — returns a fake payment reference after a short delay.
/// Replace with Razorpay/UPI in a later phase without changing contribution shape.
class MockPaymentService {
  MockPaymentService({
    Uuid? uuid,
    this.delay = const Duration(milliseconds: 800),
  }) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;
  final Duration delay;

  Future<String> pay({
    required double amount,
    required String itemTitle,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than 0');
    }
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return 'mock_${_uuid.v4()}';
  }
}
