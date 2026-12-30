import 'package:flutter_test/flutter_test.dart';
import 'package:trophy_tracker/core/domain/models.dart';
import 'package:trophy_tracker/core/domain/progress.dart';

LibraryGame _game({
  required String slug,
  required List<Trophy> trophies,
  Map<String, DateTime> earned = const {},
  String platform = 'PS5',
}) {
  return LibraryGame(
    game: GameDetail(
      slug: slug,
      title: slug,
      platform: platform,
      groups: [
        TrophyGroup(
          id: 'base',
          name: 'Jeu de base',
          isDlc: false,
          trophies: trophies,
        ),
      ],
    ),
    earned: earned,
    addedAt: DateTime(2026, 12, 30),
  );
}

const _trophies = [
  Trophy(id: '1', name: 'Platine', description: '', type: TrophyType.platinum),
  Trophy(id: '2', name: 'Or', description: '', type: TrophyType.gold),
  Trophy(id: '3', name: 'Argent', description: '', type: TrophyType.silver),
  Trophy(id: '4', name: 'Bronze', description: '', type: TrophyType.bronze),
];

void main() {
  group('computeProgress', () {
    test('calcule compteurs, pourcentage et points', () {
      final entry = _game(
        slug: 'test',
        trophies: _trophies,
        earned: {'1': DateTime(2026), '4': DateTime(2026)},
      );

      final progress = computeProgress(entry);

      expect(progress.earned, 2);
      expect(progress.total, 4);
      expect(progress.missing, 2);
      expect(progress.percent, 50);
      expect(progress.points, 300 + 15);
      expect(progress.earnedOf(TrophyType.platinum), 1);
      expect(progress.earnedOf(TrophyType.gold), 0);
      expect(progress.totalOf(TrophyType.silver), 1);
      expect(progress.platinumEarned, isTrue);
      expect(progress.complete, isFalse);
    });

    test('marque un jeu comme terminé quand tout est coché', () {
      final entry = _game(
        slug: 'test',
        trophies: _trophies,
        earned: {for (final trophy in _trophies) trophy.id: DateTime(2026)},
      );

      final progress = computeProgress(entry);
      expect(progress.complete, isTrue);
      expect(progress.percent, 100);
      expect(progress.points, 300 + 90 + 30 + 15);
    });
  });

  group('computeLibraryStats', () {
    test('agrège plusieurs jeux', () {
      final complete = _game(
        slug: 'a',
        trophies: _trophies,
        earned: {for (final trophy in _trophies) trophy.id: DateTime(2026)},
      );
      final partial = _game(
        slug: 'b',
        platform: 'PS4',
        trophies: _trophies,
        earned: {'4': DateTime(2026)},
      );

      final stats = computeLibraryStats([complete, partial]);

      expect(stats.games, 2);
      expect(stats.completedGames, 1);
      expect(stats.platinumGames, 1);
      expect(stats.earned, 5);
      expect(stats.total, 8);
      expect(stats.points, 300 + 90 + 30 + 15 + 15);
      expect(stats.percent, closeTo(62.5, 0.001));
      expect(stats.earnedByType[TrophyType.bronze], 2);
      expect(stats.totalsByType[TrophyType.platinum], 2);
      expect(stats.byPlatform['PS5'], 1);
      expect(stats.byPlatform['PS4'], 1);
    });
  });
}
