/// Solution d'un trophée extraite d'un guide PowerPyx.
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

/// Guide d'un jeu analysé depuis l'API WordPress de PowerPyx.
class ParsedGuide {
  const ParsedGuide({
    required this.slug,
    required this.title,
    required this.url,
    required this.entries,
  });

  factory ParsedGuide.fromJson(Map<String, dynamic> json) {
    return ParsedGuide(
      slug: '${json['slug'] ?? ''}',
      title: '${json['title'] ?? ''}',
      url: '${json['url'] ?? ''}',
      entries: [
        for (final raw in (json['entries'] as List<dynamic>? ?? const []))
          if (raw is Map) GuideEntry.fromJson(raw.cast<String, dynamic>()),
      ],
    );
  }

  final String slug;
  final String title;
  final String url;
  final List<GuideEntry> entries;

  Map<String, dynamic> toJson() => {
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
