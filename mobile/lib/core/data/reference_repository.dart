import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/category.dart';
import '../models/skill.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';

/// Shared read-only repository for DevPath's standardized lookup tables:
/// - EP-24: `GET /api/v1/categories`
/// - EP-05: `GET /api/v1/skills`
///
/// Used across SCR-02 (Skills Picker), SCR-03 (Job Board category chips),
/// SCR-07 (Prep Hub category chips), and SCR-08 (Edit Profile Skills).
class ReferenceRepository {
  const ReferenceRepository(this._dio);

  final Dio _dio;

  /// EP-24: Fetches all standardized categories sorted alphabetically.
  Future<List<Category>> getCategories() async {
    try {
      final response = await _dio.get<List<dynamic>>(ApiEndpoints.categories);
      return (response.data ?? const [])
          .map((item) => Category.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  /// EP-05: Fetches the complete technical skill taxonomy with nested categories.
  Future<List<Skill>> getSkills() async {
    try {
      final response = await _dio.get<List<dynamic>>(ApiEndpoints.skills);
      return (response.data ?? const [])
          .map((item) => Skill.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}

final referenceRepositoryProvider = Provider<ReferenceRepository>((ref) {
  return ReferenceRepository(ref.watch(dioProvider));
});
