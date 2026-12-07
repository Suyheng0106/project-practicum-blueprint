import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Centralized environment configuration for DevPath Mobile.
///
/// Phase 6.1 Rule #1: Never hard-code the API base URL inside screens or
/// repositories. Always read it from `.env` through this class.
class Env {
  const Env._();

  /// Base URL of the DevPath Express backend (without trailing slash).
  static String get apiBaseUrl {
    final url = dotenv.env['API_BASE_URL']?.trim();
    if (url == null || url.isEmpty) {
      return 'http://localhost:8000';
    }
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  /// Full versioned API prefix required by project conventions (`/api/v1`).
  static String get apiV1Url => '$apiBaseUrl/api/v1';
}
