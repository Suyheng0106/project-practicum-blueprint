import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

/// Repository for Candidate Profile endpoints (`features/profile`):
/// - EP-07: `PUT /api/v1/candidate/profile`
/// - EP-08: `PUT /api/v1/candidate/skills`
/// (EP-06 & EP-09 will be added here when we build SCR-08 Candidate Profile.)
class ProfileRepository {
  const ProfileRepository(this._dio);

  final Dio _dio;

  /// EP-07: Creates or updates the candidate's profile details.
  Future<void> upsertProfile({
    required String fullName,
    String? bio,
    String? university,
    String? major,
    int? yearOfStudy,
    String? portfolioUrl,
  }) async {
    try {
      await _dio.put<Map<String, dynamic>>(
        ApiEndpoints.candidateProfile,
        data: {
          'fullName': fullName.trim(),
          if (bio != null) 'bio': bio.trim(),
          if (university != null && university.trim().isNotEmpty)
            'university': university.trim(),
          if (major != null && major.trim().isNotEmpty) 'major': major.trim(),
          if (yearOfStudy != null) 'yearOfStudy': yearOfStudy,
          if (portfolioUrl != null) 'portfolioUrl': portfolioUrl.trim(),
        },
      );
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  /// EP-08: Replaces the candidate's selected technical skills.
  Future<void> updateSkills(List<String> skillIds) async {
    try {
      await _dio.put<Map<String, dynamic>>(
        ApiEndpoints.candidateSkills,
        data: {'skillIds': skillIds},
      );
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(dioProvider));
});
