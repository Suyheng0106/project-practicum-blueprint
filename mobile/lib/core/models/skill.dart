import 'category.dart';

/// Standardized technical skill returned by EP-05 (`GET /api/v1/skills`).
class Skill {
  const Skill({
    required this.id,
    required this.name,
    required this.category,
  });

  final String id;
  final String name;
  final Category category;

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      id: json['id'] as String,
      name: json['name'] as String,
      category: Category.fromJson(json['category'] as Map<String, dynamic>),
    );
  }
}
