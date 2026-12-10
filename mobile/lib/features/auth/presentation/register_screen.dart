import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/models/skill.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/reference_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/skill_chip.dart';
import '../providers/register_controller.dart';

/// SCR-02 — Candidate Registration & Skills Selection.
///
/// Pattern B UI: Pure presentation widget watching [registerControllerProvider]
/// and [skillsProvider].
/// - Step 1: Account credentials + basic profile (EP-02, EP-03, EP-07)
/// - Step 2: Categorized Skill Picker matching `SCR-02_register_skills.png` (EP-05, EP-08)
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _step1FormKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _universityController = TextEditingController();
  final _majorController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _universityController.dispose();
    _majorController.dispose();
    super.dispose();
  }

  void _onContinueStep1() {
    if (!(_step1FormKey.currentState?.validate() ?? false)) return;

    ref.read(registerControllerProvider.notifier).completeStep1(
          fullName: _fullNameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          university: _universityController.text,
          major: _majorController.text,
        );
  }

  Future<void> _onSaveSkills() async {
    final saved =
        await ref.read(registerControllerProvider.notifier).saveSkills();
    if (saved && mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final flowState = ref.watch(registerControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            // Top Segmented 2-Step Progress Bar (matches SCR-02 Figma)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: flowState.step == 2
                            ? AppColors.accentSky
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Step Badge + Back / Skip Action
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      if (flowState.step == 1) ...[
                        GestureDetector(
                          onTap: () => context.go('/login'),
                          child: const Padding(
                            padding: EdgeInsets.only(right: 10),
                            child: Icon(
                              LucideIcons.arrowLeft,
                              size: 20,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentTint,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          'Step ${flowState.step} of 2',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accentLink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (flowState.step == 2)
                    GestureDetector(
                      onTap: () => context.go('/home'),
                      child: const Text(
                        'Skip for now',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Active Step Body
            Expanded(
              child: flowState.step == 1
                  ? _buildStep1AccountForm(context, flowState)
                  : _buildStep2SkillsPicker(context, flowState),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.gapBg,
        borderRadius: BorderRadius.circular(AppRadii.control),
        border: Border.all(color: AppColors.gapBorder),
      ),
      child: Row(
        children: [
          const Icon(
            LucideIcons.circleAlert,
            size: 18,
            color: AppColors.gapText,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.gapText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1AccountForm(
    BuildContext context,
    RegisterFlowState flowState,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Form(
        key: _step1FormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Create your profile', style: textTheme.headlineLarge),
            const SizedBox(height: 8),
            Text(
              'Set up your candidate account so employers can review your technical skills.',
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: 24),

            if (flowState.errorMessage != null)
              _buildErrorBanner(flowState.errorMessage!),

            const _FieldLabel('Full name'),
            TextFormField(
              controller: _fullNameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(hintText: 'Sokha Pech'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Full name is required.' : null,
            ),
            const SizedBox(height: 16),

            const _FieldLabel('Email address'),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'sokha.pech@it.edu.kh',
              ),
              validator: (v) {
                final val = v?.trim() ?? '';
                if (val.isEmpty || !val.contains('@')) {
                  return 'Please enter a valid email address.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            const _FieldLabel('Password'),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: 'At least 8 characters',
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              validator: (v) {
                if (v == null || v.length < 8) {
                  return 'Password must be at least 8 characters long.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            const _FieldLabel('University (optional)'),
            TextFormField(
              controller: _universityController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'Royal University of Phnom Penh',
              ),
            ),
            const SizedBox(height: 16),

            const _FieldLabel('Major (optional)'),
            TextFormField(
              controller: _majorController,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _onContinueStep1(),
              decoration: const InputDecoration(hintText: 'Computer Science'),
            ),
            const SizedBox(height: 28),

            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: flowState.isSubmitting ? null : _onContinueStep1,
                child: flowState.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Continue to skills'),
                          SizedBox(width: 8),
                          Icon(LucideIcons.arrowRight, size: 18),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2SkillsPicker(
    BuildContext context,
    RegisterFlowState flowState,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final skillsAsync = ref.watch(skillsProvider);
    final selectedCount = flowState.selectedSkillIds.length;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('What do you build with?', style: textTheme.headlineLarge),
                const SizedBox(height: 8),
                Text(
                  "Select the technologies you know. We'll match them against real job requirements.",
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 20),

                // Search Skills Input
                TextField(
                  onChanged: (q) => ref
                      .read(registerControllerProvider.notifier)
                      .setSearchQuery(q),
                  decoration: const InputDecoration(
                    hintText: 'Search skills (e.g. Flutter, React, SQL)...',
                    prefixIcon: Icon(
                      LucideIcons.search,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Phase 4 Edge Case Banner ("Please select at least one skill.")
                if (flowState.errorMessage != null)
                  _buildErrorBanner(flowState.errorMessage!),

                // Categorized Skills List from EP-05
                skillsAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.accentSky,
                      ),
                    ),
                  ),
                  error: (err, _) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        _buildErrorBanner(apiErrorMessage(err)),
                        OutlinedButton(
                          onPressed: () => ref.invalidate(skillsProvider),
                          child: const Text('Retry loading skills'),
                        ),
                      ],
                    ),
                  ),
                  data: (skills) => _buildGroupedSkills(skills, flowState),
                ),
              ],
            ),
          ),
        ),

        // Sticky Bottom Bar (matches SCR-02 Figma)
        Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.hairline)),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Selected',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  Text(
                    '$selectedCount ${selectedCount == 1 ? 'skill' : 'skills'}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: flowState.isSubmitting ? null : _onSaveSkills,
                    child: flowState.isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Save & continue'),
                              SizedBox(width: 8),
                              Icon(LucideIcons.arrowRight, size: 18),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGroupedSkills(List<Skill> skills, RegisterFlowState flowState) {
    final query = flowState.searchQuery.trim().toLowerCase();
    final filtered = query.isEmpty
        ? skills
        : skills
            .where(
              (s) =>
                  s.name.toLowerCase().contains(query) ||
                  s.category.name.toLowerCase().contains(query),
            )
            .toList();

    if (filtered.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            'No matching skills found.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    // Group skills by normalized category name from EP-05
    final Map<String, List<Skill>> grouped = {};
    for (final skill in filtered) {
      grouped.putIfAbsent(skill.category.name, () => []).add(skill);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.key,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: entry.value.map((skill) {
                  final isSelected =
                      flowState.selectedSkillIds.contains(skill.id);
                  return SkillChip(
                    label: skill.name,
                    variant: isSelected
                        ? SkillChipVariant.selected
                        : SkillChipVariant.neutral,
                    onTap: () => ref
                        .read(registerControllerProvider.notifier)
                        .toggleSkill(skill.id),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
    );
  }
}
