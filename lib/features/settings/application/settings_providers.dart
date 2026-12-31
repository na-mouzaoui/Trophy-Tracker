import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/guide.dart';
import '../../library/application/library_providers.dart';
import '../data/settings_repository.dart';

const guideSourceKey = 'guide_source';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(appDatabaseProvider)),
);

final guideSourceProvider =
    AsyncNotifierProvider<GuideSourceController, GuideSource>(
      GuideSourceController.new,
    );

/// Source des solutions choisie dans les paramètres (PowerPyx par défaut).
class GuideSourceController extends AsyncNotifier<GuideSource> {
  @override
  Future<GuideSource> build() async {
    final stored = await ref
        .watch(settingsRepositoryProvider)
        .get(guideSourceKey);
    return GuideSource.values.firstWhere(
      (source) => source.name == stored,
      orElse: () => GuideSource.powerPyx,
    );
  }

  Future<void> select(GuideSource source) async {
    state = AsyncData(source);
    await ref.read(settingsRepositoryProvider).set(guideSourceKey, source.name);
  }
}
