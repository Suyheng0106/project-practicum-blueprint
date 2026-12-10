import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../profile/data/profile_repository.dart';
import 'auth_provider.dart';

/// Immutable state snapshot for the 2-step SCR-02 onboarding wizard.
class RegisterFlowState {
  const RegisterFlowState({
    this.step = 1,
    this.selectedSkillIds = const {},
    this.searchQuery = '',
    this.isSubmitting = false,
    this.errorMessage,
  });

  /// `1` = Create Account & Basic Profile, `2` = Select Technical Skills.
  final int step;
  final Set<String> selectedSkillIds;
  final String searchQuery;
  final bool isSubmitting;
  final String? errorMessage;

  RegisterFlowState copyWith({
    int? step,
    Set<String>? selectedSkillIds,
    String? searchQuery,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RegisterFlowState(
      step: step ?? this.step,
      selectedSkillIds: selectedSkillIds ?? this.selectedSkillIds,
      searchQuery: searchQuery ?? this.searchQuery,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Pattern B Controller for SCR-02 (Registration & Skills Selection).
///
/// Orchestrates:
/// - Step 1: EP-02 (register) -> EP-03 (login & save JWT) -> EP-07 (create profile)
/// - Step 2: Skill selection + search + EP-08 (save candidate skills)
class RegisterController extends Notifier<RegisterFlowState> {
  @override
  RegisterFlowState build() => const RegisterFlowState();

  /// Step 1 -> Step 2: Creates the user account, stores JWT, creates the
  /// required `CandidateProfile` row, and advances to the Skills Picker.
  Future<void> completeStep1({
    required String fullName,
    required String email,
    required String password,
    String? university,
    String? major,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      await ref
          .read(authControllerProvider.notifier)
          .registerAndLogin(email: email, password: password);

      await ref
          .read(profileRepositoryProvider)
          .upsertProfile(
            fullName: fullName,
            university: university,
            major: major,
          );

      state = state.copyWith(step: 2, isSubmitting: false, clearError: true);
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: apiErrorMessage(e),
      );
    }
  }

  /// Updates the live search text used to filter skills on Step 2.
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Adds or removes [skillId] from `state.selectedSkillIds` immutably.
  void toggleSkill(String skillId) {
    final updated = Set<String>.from(state.selectedSkillIds);
    if (updated.contains(skillId)) {
      updated.remove(skillId);
    } else {
      updated.add(skillId);
    }
    state = state.copyWith(selectedSkillIds: updated, clearError: true);
  }

  /// Step 2 -> Complete: Enforces Phase 4 edge case (`>= 1` skill selected)
  /// and saves skills via EP-08 (`PUT /api/v1/candidate/skills`).
  /// Returns `true` when saved so the screen can navigate to `/home`.
  Future<bool> saveSkills() async {
    if (state.selectedSkillIds.isEmpty) {
      state = state.copyWith(errorMessage: 'Please select at least one skill.');
      return false;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      await ref
          .read(profileRepositoryProvider)
          .updateSkills(state.selectedSkillIds.toList());
      state = state.copyWith(isSubmitting: false, clearError: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: apiErrorMessage(e),
      );
      return false;
    }
  }
}

final registerControllerProvider =
    NotifierProvider.autoDispose<RegisterController, RegisterFlowState>(
      RegisterController.new,
    );
