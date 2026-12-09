/// Represents the authenticated DevPath user returned by EP-02, EP-03, and EP-04.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.role,
  });

  final String id;
  final String email;

  /// `'CANDIDATE'` or `'EMPLOYER'`.
  final String role;

  bool get isCandidate => role.toUpperCase() == 'CANDIDATE';

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
    );
  }
}

/// Payload returned by EP-03 (`POST /api/v1/auth/login`).
class AuthResponse {
  const AuthResponse({
    required this.token,
    required this.user,
  });

  final String token;
  final AuthUser user;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] as String,
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}
