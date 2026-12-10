/// Centralized API route paths mapped 1-to-1 with Phase 3.4 Endpoint IDs.
///
/// Defining every path here prevents magic strings, missing leading slashes,
/// and mismatches between repositories and Dio interceptors.
class ApiEndpoints {
  const ApiEndpoints._();

  // Baseline & Auth
  static const String health = '/health'; // EP-01
  static const String register = '/auth/register'; // EP-02
  static const String login = '/auth/login'; // EP-03
  static const String me = '/auth/me'; // EP-04

  // Standardized Lookup Tables
  static const String skills = '/skills'; // EP-05
  static const String categories = '/categories'; // EP-24

  // Candidate Profile & Portfolio
  static const String candidateProfile = '/candidate/profile'; // EP-06, EP-07
  static const String candidateSkills = '/candidate/skills'; // EP-08
  static const String candidateProjects = '/candidate/projects'; // EP-09

  // Jobs, Skill Fit, Bookmarks & Applications
  static const String jobs = '/jobs'; // EP-10
  static String jobById(String id) => '/jobs/$id'; // EP-11
  static String jobFit(String id) => '/jobs/$id/fit'; // EP-12
  static const String savedJobs = '/candidate/saved-jobs'; // EP-13
  static String jobSave(String id) => '/jobs/$id/save'; // EP-14, EP-15
  static String jobApply(String id) => '/jobs/$id/apply'; // EP-16
  static const String candidateApplications = '/candidate/applications'; // EP-17

  // Preparation Hub
  static const String candidateGuides = '/candidate/guides'; // EP-23
}
