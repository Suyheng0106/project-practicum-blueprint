/// Standardized category item returned by EP-24 (`GET /api/v1/categories`)
/// and nested inside Skills, Job Listings, and Preparation Guides.
class Category {
  const Category({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }
}
