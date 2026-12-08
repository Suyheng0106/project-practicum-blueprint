import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/env.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/match_ring.dart';
import 'core/widgets/skill_chip.dart';
import 'core/widgets/status_pill.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  // ProviderScope is the root container required by Riverpod to hold state.
  runApp(const ProviderScope(child: DevPathApp()));
}

class DevPathApp extends StatelessWidget {
  const DevPathApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevPath',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const _DesignSandboxScreen(),
    );
  }
}

/// Temporary sandbox screen showing Phase 4 tokens & shared components.
/// Replaced by GoRouter + SCR-01 in Step B3.
class _DesignSandboxScreen extends StatelessWidget {
  const _DesignSandboxScreen();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('DevPath', style: textTheme.headlineLarge),
              const SizedBox(height: 6),
              Text(
                'API Base: ${Env.apiV1Url}',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.accentLink,
                ),
              ),
              const SizedBox(height: 24),
              Text('Status Pills', style: textTheme.titleMedium),
              const SizedBox(height: 10),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusPill(status: 'SUBMITTED'),
                  StatusPill(status: 'UNDER_REVIEW'),
                  StatusPill(status: 'ACCEPTED'),
                  StatusPill(status: 'REJECTED'),
                ],
              ),
              const SizedBox(height: 24),
              Text('Skill Chips', style: textTheme.titleMedium),
              const SizedBox(height: 10),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SkillChip(label: 'Flutter', variant: SkillChipVariant.matched),
                  SkillChip(label: 'Docker', variant: SkillChipVariant.missing),
                  SkillChip(label: 'TypeScript', variant: SkillChipVariant.selected),
                  SkillChip(label: 'Git', variant: SkillChipVariant.neutral),
                ],
              ),
              const SizedBox(height: 24),
              Text('Signature Match Rings', style: textTheme.titleMedium),
              const SizedBox(height: 12),
              const Row(
                children: [
                  MatchRing(percentage: 33, size: 36),
                  SizedBox(width: 16),
                  MatchRing(percentage: 67, size: 48),
                  SizedBox(width: 16),
                  MatchRing(percentage: 85, size: 96),
                ],
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: () {},
                child: const Text('Primary Ink Action'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {},
                child: const Text('Secondary Action'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
