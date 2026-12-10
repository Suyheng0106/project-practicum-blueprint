import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/reference_repository.dart';
import '../models/category.dart';
import '../models/skill.dart';

/// Cached server state for EP-24 (`GET /api/v1/categories`).
///
/// Because this is a non-autoDispose `FutureProvider`, Riverpod fetches the
/// categories once from the backend and caches them in memory for SCR-03,
/// SCR-07, etc.
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return ref.watch(referenceRepositoryProvider).getCategories();
});

/// Cached server state for EP-05 (`GET /api/v1/skills`).
final skillsProvider = FutureProvider<List<Skill>>((ref) async {
  return ref.watch(referenceRepositoryProvider).getSkills();
});
