/// Source des solutions de trophées, choisie par l'utilisateur.
enum GuideSource {
  powerPyx('PowerPyx', 'Anglais, traduit en français sur l’appareil'),
  psthc('PSTHC', 'Français');

  const GuideSource(this.label, this.description);

  final String label;
  final String description;
}

/// Solution d'un trophée extraite d'un guide.
class GuideEntry {
  const GuideEntry({
    required this.name,
    required this.description,
    required this.type,
    required this.solution,
    required this.videoIds,
  });

  factory GuideEntry.fromJson(Map<String, dynamic> json) {
    return GuideEntry(
      name: '${json['name'] ?? ''}',
      description: '${json['description'] ?? ''}',
      type: json['type'] is String ? json['type'] as String : null,
      solution: '${json['solution'] ?? ''}',
      videoIds: [
        for (final id in (json['videoIds'] as List<dynamic>? ?? const []))
          '$id',
      ],
    );
  }

  final String name;
  final String description;
  final String? type;

  /// Solution en texte brut (les balises HTML du guide sont retirées).
  final String solution;
  final List<String> videoIds;

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'type': type,
    'solution': solution,
    'videoIds': videoIds,
  };
}

/// Guide d'un jeu analysé depuis une source de solutions.
class ParsedGuide {
  const ParsedGuide({
    this.source = GuideSource.powerPyx,
    required this.slug,
    required this.title,
    required this.url,
    required this.entries,
  });

  factory ParsedGuide.fromJson(Map<String, dynamic> json) {
    final sourceName = '${json['source'] ?? GuideSource.powerPyx.name}';
    return ParsedGuide(
      source: GuideSource.values.firstWhere(
        (source) => source.name == sourceName,
        orElse: () => GuideSource.powerPyx,
      ),
      slug: '${json['slug'] ?? ''}',
      title: '${json['title'] ?? ''}',
      url: '${json['url'] ?? ''}',
      entries: [
        for (final raw in (json['entries'] as List<dynamic>? ?? const []))
          if (raw is Map) GuideEntry.fromJson(raw.cast<String, dynamic>()),
      ],
    );
  }

  final GuideSource source;
  final String slug;
  final String title;
  final String url;
  final List<GuideEntry> entries;

  Map<String, dynamic> toJson() => {
    'source': source.name,
    'slug': slug,
    'title': title,
    'url': url,
    'entries': [for (final entry in entries) entry.toJson()],
  };
}

/// Guide dont les entrées sont appariées aux trophées d'un jeu.
class MatchedGuide {
  const MatchedGuide({required this.guide, required this.byTrophyId});

  final ParsedGuide guide;

  /// Identifiant du trophée -> entrée correspondante du guide.
  final Map<String, GuideEntry> byTrophyId;

  GuideEntry? entryFor(String trophyId) => byTrophyId[trophyId];
}
