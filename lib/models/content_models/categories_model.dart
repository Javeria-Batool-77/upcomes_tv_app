class Category {
  final String? id;
  final String categoryId;
  final String categoryName;
  final int parentId;
  final DateTime? added;
  final DateTime? lastUpdated;

  Category({
    this.id,
    required this.categoryId,
    required this.categoryName,
    required this.parentId,
    this.added,
    this.lastUpdated,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id']?.toString(),
      categoryId: json['category_id'] ?? '',
      categoryName: json['category_name'] ?? '',
      parentId: json['parent_id'] ?? 0,
      added: json['added'] != null ? DateTime.tryParse(json['added']) : null,
      lastUpdated:
          json['last_updated'] != null ? DateTime.tryParse(json['last_updated']) : null,
    );
  }
}
