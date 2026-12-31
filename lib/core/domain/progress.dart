import 'models.dart';

/// Barème officiel des points de trophées PlayStation.
const trophyPoints = <TrophyType, int>{
  TrophyType.platinum: 300,
  TrophyType.gold: 90,
  TrophyType.silver: 30,
  TrophyType.bronze: 15,
};

class TrophyProgress {
  const TrophyProgress({
    required this.earned,
    required this.total,
    required this.points,
    required this.totalPoints,
    required this.earnedByType,
    required this.totalsByType,
  });

  final int earned;
  final int total;

  /// Points des trophées obtenus (barème PlayStation).
  final int points;

  /// Points de tous les trophées du jeu (barème PlayStation).
  final int totalPoints;
  final Map<TrophyType, int> earnedByType;
  final Map<TrophyType, int> totalsByType;

  int get missing => total - earned;

  /// Pourcentage de complétion pondéré par la valeur des trophées, comme sur
  /// PlayStation (un platine ou un or pèse plus qu'un bronze).
  double get percent => totalPoints == 0 ? 0 : points / totalPoints * 100;

  bool get complete => total > 0 && earned == total;

  bool get platinumEarned => (earnedByType[TrophyType.platinum] ?? 0) > 0;

  int earnedOf(TrophyType type) => earnedByType[type] ?? 0;

  int totalOf(TrophyType type) => totalsByType[type] ?? 0;
}

TrophyProgress computeProgress(LibraryGame entry) {
  final earnedByType = {for (final type in TrophyType.values) type: 0};
  final totalsByType = {for (final type in TrophyType.values) type: 0};
  var earned = 0;
  var total = 0;
  var points = 0;
  var totalPoints = 0;

  for (final trophy in entry.game.allTrophies) {
    total++;
    totalPoints += trophyPoints[trophy.type]!;
    totalsByType[trophy.type] = totalsByType[trophy.type]! + 1;
    if (entry.earned.containsKey(trophy.id)) {
      earned++;
      earnedByType[trophy.type] = earnedByType[trophy.type]! + 1;
      points += trophyPoints[trophy.type]!;
    }
  }

  return TrophyProgress(
    earned: earned,
    total: total,
    points: points,
    totalPoints: totalPoints,
    earnedByType: earnedByType,
    totalsByType: totalsByType,
  );
}

class LibraryStats {
  const LibraryStats({
    required this.games,
    required this.completedGames,
    required this.platinumGames,
    required this.earned,
    required this.total,
    required this.points,
    required this.totalPoints,
    required this.earnedByType,
    required this.totalsByType,
    required this.byPlatform,
  });

  final int games;
  final int completedGames;
  final int platinumGames;
  final int earned;
  final int total;
  final int points;
  final int totalPoints;
  final Map<TrophyType, int> earnedByType;
  final Map<TrophyType, int> totalsByType;
  final Map<String, int> byPlatform;

  double get percent => totalPoints == 0 ? 0 : points / totalPoints * 100;

  int earnedOf(TrophyType type) => earnedByType[type] ?? 0;

  int totalOf(TrophyType type) => totalsByType[type] ?? 0;
}

LibraryStats computeLibraryStats(List<LibraryGame> library) {
  final earnedByType = {for (final type in TrophyType.values) type: 0};
  final totalsByType = {for (final type in TrophyType.values) type: 0};
  final byPlatform = <String, int>{'PS4': 0, 'PS5': 0};
  var completedGames = 0;
  var platinumGames = 0;
  var earned = 0;
  var total = 0;
  var points = 0;
  var totalPoints = 0;

  for (final entry in library) {
    final progress = computeProgress(entry);
    earned += progress.earned;
    total += progress.total;
    points += progress.points;
    totalPoints += progress.totalPoints;
    if (progress.complete) completedGames++;
    if (progress.platinumEarned) platinumGames++;
    byPlatform[entry.game.platform] =
        (byPlatform[entry.game.platform] ?? 0) + 1;
    for (final type in TrophyType.values) {
      earnedByType[type] = earnedByType[type]! + progress.earnedOf(type);
      totalsByType[type] = totalsByType[type]! + progress.totalOf(type);
    }
  }

  return LibraryStats(
    games: library.length,
    completedGames: completedGames,
    platinumGames: platinumGames,
    earned: earned,
    total: total,
    points: points,
    totalPoints: totalPoints,
    earnedByType: earnedByType,
    totalsByType: totalsByType,
    byPlatform: byPlatform,
  );
}
