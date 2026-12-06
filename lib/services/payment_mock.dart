import 'package:uuid/uuid.dart';

/// Mock payment gateway — returns a fake payment reference after a short delay.
/// Replace with Razorpay/UPI in a later phase without changing contribution shape.
class MockPaymentService {
  MockPaymentService({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  Future<String> pay({
    required double amount,
    required String itemTitle,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than 0');
    }
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return 'mock_${_uuid.v4()}';
  }
}
