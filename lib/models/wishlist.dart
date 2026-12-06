class Wishlist {
  const Wishlist({
    required this.id,
    required this.ownerId,
    required this.coupleDisplayName,
    required this.slug,
    required this.createdAt,
  });

  final String id;
  final String ownerId;
  final String coupleDisplayName;
  final String slug;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'coupleDisplayName': coupleDisplayName,
        'slug': slug,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Wishlist.fromMap(String id, Map<String, dynamic> map) {
    return Wishlist(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      coupleDisplayName: map['coupleDisplayName'] as String? ?? '',
      slug: map['slug'] as String? ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
