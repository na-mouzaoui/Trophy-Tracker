import 'package:html/parser.dart' as html_parser;

import '../domain/guide.dart';
import 'powerpyx_parsers.dart';

/// Analyse des pages PSTHC (recherche de jeux et guides de trophées en français).

class PsthcSearchResult {
  const PsthcSearchResult({
    required this.slug,
    required this.title,
    required this.platform,
    required this.guideUrl,
    required this.totalTrophies,
  });

  final String slug;
  final String title;
  final String platform;
  final String? guideUrl;
  final int totalTrophies;
}

String _clean(String? value) {
  return (value ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Extrait les jeux correspondant à une recherche PSTHC.
List<PsthcSearchResult> parsePsthcSearch(String html) {
  final document = html_parser.parse(html);
  final results = <PsthcSearchResult>[];

  for (final block in document.querySelectorAll(
    'div.horizontal-game-block.game',
  )) {
    final center = block.querySelector('a.game-center');
    final href = center?.attributes['href'] ?? '';
    final slugMatch = RegExp(r'^/games/([^/]+)/').firstMatch(href);
    final slug = slugMatch?.group(1);
    final title = _clean(block.querySelector('.game-name h3')?.text);
    if (slug == null || slug.isEmpty || title.isEmpty) continue;

    var platform = '';
    for (final badge in block.querySelectorAll('.game-name .jeu-pf')) {
      final classes = badge.classes;
      final label = _clean(badge.text).toLowerCase();
      if (classes.contains('jeu-pf-ps5') || label == 'ps5') {
        platform = 'PS5';
      } else if (classes.contains('jeu-pf-ps4') || label == 'ps4') {
        platform = 'PS4';
      } else if (classes.contains('jeu-pf-ps3') || label == 'ps3') {
        platform = 'PS3';
      } else if (classes.contains('jeu-pf-psvita') ||
          classes.contains('jeu-pf-vita') ||
          label == 'psvita' ||
          label == 'vita') {
        platform = 'PS Vita';
      }
      if (platform.isNotEmpty) break;
    }

    final guideLink = block.querySelector('a.guide-note')?.attributes['href'];
    String? guideUrl;
    if (guideLink != null && guideLink.endsWith('/guide')) {
      guideUrl = guideLink.startsWith('http')
          ? guideLink
          : 'https://www.psthc.fr$guideLink';
    }

    var totalTrophies = 0;
    for (final selector in ['.platine', '.gold', '.silver', '.bronze']) {
      final text = block.querySelector('.game-trophies $selector')?.text;
      totalTrophies += int.tryParse(_clean(text)) ?? 0;
    }

    results.add(
      PsthcSearchResult(
        slug: slug,
        title: title,
        platform: platform,
        guideUrl: guideUrl,
        totalTrophies: totalTrophies,
      ),
    );
  }
  return results;
}

/// Numéros des pages de DLC d'un guide (`/guide/dlc/1`, `/guide/dlc/2`…).
List<int> parsePsthcDlcIds(String html, String slug) {
  final document = html_parser.parse(html);
  final pattern = RegExp('/games/${RegExp.escape(slug)}/guide/dlc/(\\d+)');
  final ids = <int>{};
  for (final link in document.querySelectorAll('a[href*="/guide/dlc/"]')) {
    final href = link.attributes['href'] ?? '';
    final match = pattern.firstMatch(href);
    final id = int.tryParse(match?.group(1) ?? '');
    if (id != null) ids.add(id);
  }
  final sorted = ids.toList()..sort();
  return sorted;
}

const _typeByLevel = <String, String>{
  'platine': 'platinum',
  'platinum': 'platinum',
  'or': 'gold',
  'gold': 'gold',
  'argent': 'silver',
  'silver': 'silver',
  'bronze': 'bronze',
};

/// Extrait les solutions et vidéos des trophées d'une page de guide PSTHC.
List<GuideEntry> parsePsthcGuideEntries(String html) {
  final document = html_parser.parse(html);
  final entries = <GuideEntry>[];

  for (final line in document.querySelectorAll('div.guide_line')) {
    final name = _clean(
      line.attributes['data-name'] ??
          line.querySelector('.guide_trophy h3 a')?.text,
    );
    if (name.isEmpty) continue;

    final level = (line.attributes['data-niveau'] ?? '').toLowerCase();
    final description = _clean(
      line.querySelector('.guide_trophy_description')?.text,
    );
    final solutionHtml =
        line.querySelector('.guide_trophy_guide')?.innerHtml ?? '';
    final solution = solutionToPlainText(solutionHtml);

    entries.add(
      GuideEntry(
        name: name,
        description: description,
        type: _typeByLevel[level],
        solution: solution,
        videoIds: extractYouTubeIds(solutionHtml),
      ),
    );
  }
  return entries;
}

/// Assemble les entrées de la page de base et des pages DLC d'un guide.
ParsedGuide? buildPsthcGuide({
  required String slug,
  required String title,
  required String url,
  required List<String> pagesHtml,
}) {
  final entries = <GuideEntry>[];
  for (final html in pagesHtml) {
    entries.addAll(parsePsthcGuideEntries(html));
  }
  if (entries.isEmpty) return null;
  return ParsedGuide(
    source: GuideSource.psthc,
    slug: slug,
    title: title,
    url: url,
    entries: entries,
  );
}
