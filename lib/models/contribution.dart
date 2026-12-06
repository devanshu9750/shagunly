class Contribution {
  const Contribution({
    required this.id,
    required this.itemId,
    required this.amount,
    required this.isAnonymous,
    required this.status,
    required this.createdAt,
    this.guestName,
    this.paymentRef,
  });

  final String id;
  final String itemId;
  final String? guestName;
  final bool isAnonymous;
  final double amount;
  final String status;
  final DateTime createdAt;
  final String? paymentRef;

  String get displayName {
    if (isAnonymous || guestName == null || guestName!.trim().isEmpty) {
      return 'Anonymous';
    }
    return guestName!.trim();
  }

  Map<String, dynamic> toMap() => {
        'itemId': itemId,
        'guestName': guestName,
        'isAnonymous': isAnonymous,
        'amount': amount,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'paymentRef': paymentRef,
      };

  factory Contribution.fromMap(String id, Map<String, dynamic> map) {
    return Contribution(
      id: id,
      itemId: map['itemId'] as String? ?? '',
      guestName: map['guestName'] as String?,
      isAnonymous: map['isAnonymous'] as bool? ?? true,
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      status: map['status'] as String? ?? 'mock_success',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      paymentRef: map['paymentRef'] as String?,
    );
  }
}
