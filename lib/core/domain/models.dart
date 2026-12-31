enum TrophyType { platinum, gold, silver, bronze }

class Trophy {
  const Trophy({
    required this.id,
    required this.name,
    this.nameEn,
    required this.description,
    required this.type,
    this.icon,
    this.hidden = false,
    this.rarity,
  });

  final String id;

  /// Nom affiché (traduit en français quand disponible).
  final String name;

  /// Nom d'origine en anglais, utilisé pour retrouver les solutions des guides.
  final String? nameEn;
  final String description;
  final TrophyType type;
  final String? icon;
  final bool hidden;

  /// Pourcentage de joueurs ayant obtenu le trophée (plus bas = plus rare).
  final double? rarity;
}

class TrophyGroup {
  const TrophyGroup({
    required this.id,
    required this.name,
    required this.isDlc,
    required this.trophies,
  });

  final String id;
  final String name;
  final bool isDlc;
  final List<Trophy> trophies;
}

class GameDetail {
  const GameDetail({
    required this.slug,
    required this.title,
    required this.platform,
    this.image,
    required this.groups,
  });

  final String slug;
  final String title;
  final String platform;
  final String? image;
  final List<TrophyGroup> groups;

  List<Trophy> get allTrophies => [
    for (final group in groups) ...group.trophies,
  ];

  int get totalTrophies => allTrophies.length;
}

class GameSearchResult {
  const GameSearchResult({
    required this.slug,
    required this.title,
    required this.platform,
    this.image,
    required this.trophyCount,
    this.players,
  });

  final String slug;
  final String title;
  final String platform;
  final String? image;
  final int trophyCount;
  final int? players;
}

/// Jeu de la bibliothèque locale avec la date d'obtention de chaque trophée.
class LibraryGame {
  const LibraryGame({
    required this.game,
    required this.earned,
    required this.addedAt,
  });

  final GameDetail game;

  /// Identifiant du trophée -> date d'obtention.
  final Map<String, DateTime> earned;
  final DateTime addedAt;
}
