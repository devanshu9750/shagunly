class WishlistItem {
  const WishlistItem({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.fundedAmount,
    required this.sortOrder,
    this.description,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String? description;
  final double targetAmount;
  final double fundedAmount;
  final String? imageUrl;
  final int sortOrder;

  double get remaining => (targetAmount - fundedAmount).clamp(0, targetAmount);

  double get progress {
    if (targetAmount <= 0) return 0;
    return (fundedAmount / targetAmount).clamp(0.0, 1.0);
  }

  bool get isFullyFunded => fundedAmount >= targetAmount;

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'targetAmount': targetAmount,
        'fundedAmount': fundedAmount,
        'imageUrl': imageUrl,
        'sortOrder': sortOrder,
      };

  factory WishlistItem.fromMap(String id, Map<String, dynamic> map) {
    return WishlistItem(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String?,
      targetAmount: (map['targetAmount'] as num?)?.toDouble() ?? 0,
      fundedAmount: (map['fundedAmount'] as num?)?.toDouble() ?? 0,
      imageUrl: map['imageUrl'] as String?,
      sortOrder: map['sortOrder'] as int? ?? 0,
    );
  }

  WishlistItem copyWith({
    String? title,
    String? description,
    double? targetAmount,
    double? fundedAmount,
    String? imageUrl,
    int? sortOrder,
  }) {
    return WishlistItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      targetAmount: targetAmount ?? this.targetAmount,
      fundedAmount: fundedAmount ?? this.fundedAmount,
      imageUrl: imageUrl ?? this.imageUrl,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
