import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/models.dart';
import '../../../core/network/psntl_client.dart';
import '../data/app_database.dart';
import '../data/library_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => LibraryRepository(ref.watch(appDatabaseProvider)),
);

final libraryProvider = StreamProvider<List<LibraryGame>>(
  (ref) => ref.watch(libraryRepositoryProvider).watchLibrary(),
);

final gameProvider = StreamProvider.family<LibraryGame?, String>(
  (ref, slug) => ref.watch(libraryRepositoryProvider).watchGame(slug),
);

final gameImportServiceProvider = Provider<GameImportService>(
  (ref) => GameImportService(
    client: ref.watch(psntlClientProvider),
    repository: ref.watch(libraryRepositoryProvider),
  ),
);

/// Importe un jeu depuis PSNTL dans la bibliothèque locale s'il n'y est pas déjà.
class GameImportService {
  const GameImportService({required this.client, required this.repository});

  final PsntlClient client;
  final LibraryRepository repository;

  Future<void> ensureImported(String slug) async {
    if (await repository.hasGame(slug)) return;
    final detail = await client.fetchGame(slug);
    await repository.importGame(detail);
  }
}
