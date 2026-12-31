import 'dart:math' as math;

import 'package:html/parser.dart' as html_parser;

import '../domain/guide.dart';
import '../domain/models.dart';
import 'psntl_parsers.dart';

/// Analyse des guides PowerPyx (API WordPress publique) : classement des
/// candidats, extraction des solutions et des vidéos, appariement aux trophées.

const _spellingAliases = <String, String>{
  'honour': 'honor',
  'honours': 'honors',
  'honoured': 'honored',
  'honouring': 'honoring',
  'armour': 'armor',
  'armours': 'armors',
  'armoured': 'armored',
  'colour': 'color',
  'colours': 'colors',
  'coloured': 'colored',
  'centre': 'center',
  'centres': 'centers',
  'favourite': 'favorite',
  'favourites': 'favorites',
  'defence': 'defense',
  'licence': 'license',
  'theatre': 'theater',
  'grey': 'gray',
};

const _foldMap = <String, String>{
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ñ': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'ÿ': 'y',
  'œ': 'oe',
  'æ': 'ae',
  'ß': 'ss',
};

String _fold(String input) {
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_foldMap[char] ?? char);
  }
  return buffer.toString();
}

/// Minuscules, sans accents ni ponctuation : sert à apparier les noms.
String normalizeTrophyName(String value) {
  final text = _fold(
    value
        .replaceAll(RegExp(r'[™®©]'), ' ')
        .replaceAll('&', ' and ')
        .replaceAll(RegExp(r"[’'`]"), ''),
  ).replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
  if (text.isEmpty) return '';
  return text
      .split(' ')
      .map((token) => _spellingAliases[token] ?? token)
      .join(' ');
}

const _roman = <String, String>{
  'ii': '2',
  'iii': '3',
  'iv': '4',
  'v': '5',
  'vi': '6',
  'vii': '7',
  'viii': '8',
  'ix': '9',
  'x': '10',
  'xi': '11',
  'xii': '12',
  'xiii': '13',
  'xiv': '14',
  'xv': '15',
  'xvi': '16',
  'xvii': '17',
  'xviii': '18',
  'xix': '19',
  'xx': '20',
};

const _noiseTokens = <String>{
  'the',
  'a',
  'an',
  'of',
  'and',
  'or',
  'in',
  'on',
  'for',
  'to',
  'at',
  'by',
  'with',
  'de',
  'du',
  'des',
  'la',
  'le',
  'les',
  'et',
  'un',
  'une',
  'part',
  'trophy',
  'trophies',
  'guide',
  'guides',
  'roadmap',
  'walkthrough',
  'tips',
  'list',
  'ps5',
  'ps4',
  'ps3',
  'psvita',
  'vita',
  'psn',
  'pc',
  'xbox',
  'switch',
};

const _editionTokens = <String>{
  'remake',
  'remaster',
  'remastered',
  'edition',
  'hd',
  'deluxe',
  'definitive',
  'complete',
  'director',
  'directors',
  'cut',
  'collection',
  'goty',
  'ultimate',
  'gold',
  'enhanced',
  'game',
  'vr',
};

const _numeralPrefixes = <String>{
  'part',
  'chapter',
  'episode',
  'vol',
  'volume',
  'act',
};

List<String> titleTokens(String value) {
  final raw = normalizeTrophyName(value)
      .split(' ')
      .where((t) => t.isNotEmpty)
      .toList();
  final tokens = <String>[];
  for (var index = 0; index < raw.length; index++) {
    final original = raw[index];
    var token = original;
    if (_roman.containsKey(token)) {
      token = _roman[token]!;
    } else if (token == 'i' &&
        index > 0 &&
        _numeralPrefixes.contains(raw[index - 1])) {
      token = '1';
    }
    if (_noiseTokens.contains(token) || _editionTokens.contains(token)) {
      continue;
    }
    tokens.add(token);
  }
  return tokens;
}

class GuideCandidate {
  const GuideCandidate({
    required this.slug,
    required this.url,
    required this.title,
    required this.content,
    required this.score,
    required this.coverage,
    required this.extra,
  });

  final String slug;
  final String url;
  final String title;
  final String content;
  final double score;
  final double coverage;
  final int extra;
}

/// Note la correspondance entre un titre de jeu et un slug de guide.
({double score, double coverage, int extra}) scoreGuideSlug({
  required String gameTitle,
  required String platform,
  required String slug,
}) {
  final titleSet = titleTokens(gameTitle).toSet();
  final slugSet = titleTokens(slug).toSet();
  if (titleSet.isEmpty || slugSet.isEmpty) {
    return (score: 0, coverage: 0, extra: 0);
  }

  var common = 0;
  for (final token in titleSet) {
    if (slugSet.contains(token)) common++;
  }
  final coverage = common / titleSet.length;
  final precision = common / slugSet.length;
  final extra = slugSet.length - common;
  var score = coverage * 0.75 + precision * 0.25;

  final slugLower = slug.toLowerCase();
  final slugPs5 = RegExp(r'(^|-)ps5(-|$)').hasMatch(slugLower);
  final slugPs4 = RegExp(r'(^|-)ps4(-|$)').hasMatch(slugLower);
  if (platform == 'PS4' && slugPs5 && !slugPs4) {
    return (score: 0, coverage: coverage, extra: extra);
  }
  if (platform == 'PS5' && slugPs4 && !slugPs5) {
    return (score: 0, coverage: coverage, extra: extra);
  }
  if ((platform == 'PS5' && slugPs5) || (platform == 'PS4' && slugPs4)) {
    score += 0.05;
  }

  final titleLower = normalizeTrophyName(gameTitle);
  final titleIsRemaster = RegExp(r'(^| )(remake|remaster|remastered)( |$)')
      .hasMatch(titleLower);
  final slugIsRemaster = RegExp(r'(^|-)(remake|remaster|remastered)(-|$)')
      .hasMatch(slugLower);
  if (titleIsRemaster && slugIsRemaster) {
    score += 0.03;
  } else if (!titleIsRemaster && slugIsRemaster) {
    score -= 0.02;
  }
  return (score: score, coverage: coverage, extra: extra);
}

/// Classe les candidats renvoyés par la recherche WordPress de PowerPyx.
List<GuideCandidate> rankGuideCandidates({
  required String gameTitle,
  required String platform,
  required List<Map<String, dynamic>> candidates,
}) {
  final ranked = <GuideCandidate>[];
  for (final raw in candidates) {
    final slug = '${raw['slug'] ?? ''}';
    if (slug.isEmpty) continue;
    final titleRaw = raw['title'];
    final title = cleanText(
      titleRaw is Map ? '${titleRaw['rendered'] ?? ''}' : '$titleRaw',
    );
    final contentRaw = raw['content'];
    final content = contentRaw is Map
        ? '${contentRaw['rendered'] ?? ''}'
        : '${raw['content'] ?? ''}';
    final scoring = scoreGuideSlug(
      gameTitle: gameTitle,
      platform: platform,
      slug: slug,
    );
    if (scoring.coverage < 0.6 || scoring.score < 0.55) continue;
    ranked.add(
      GuideCandidate(
        slug: slug,
        url: '${raw['link'] ?? ''}',
        title: title,
        content: content,
        score: scoring.score,
        coverage: scoring.coverage,
        extra: scoring.extra,
      ),
    );
  }
  ranked.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    final byExtra = a.extra.compareTo(b.extra);
    if (byExtra != 0) return byExtra;
    return a.slug.length.compareTo(b.slug.length);
  });
  return ranked;
}

final _youtubeRe = RegExp(
  r'(?:youtube(?:-nocookie)?\.com/(?:embed/|watch\?v=|v/|shorts/)|youtu\.be/)([A-Za-z0-9_-]{11})',
  caseSensitive: false,
);

final _dataEmbedRe = RegExp(
  r'''data-embed=["']([A-Za-z0-9_-]{11})["']''',
  caseSensitive: false,
);

List<String> extractYouTubeIds(String html) {
  final ids = <String>[];
  for (final match in _youtubeRe.allMatches(html)) {
    final id = match.group(1)!;
    if (!ids.contains(id)) ids.add(id);
  }
  for (final match in _dataEmbedRe.allMatches(html)) {
    final id = match.group(1)!;
    if (!ids.contains(id)) ids.add(id);
  }
  return ids;
}

/// Convertit le HTML d'une solution en texte brut lisible.
String solutionToPlainText(String html) {
  var source = html
      .replaceAll(
        RegExp(r'<(script|style|iframe)[\s\S]*?</\1>', caseSensitive: false),
        '',
      )
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '\n• ')
      .replaceAll(
        RegExp(
          r'</(p|div|li|ul|ol|h[1-6]|tr|table|blockquote)>',
          caseSensitive: false,
        ),
        '\n',
      )
      .replaceAll(RegExp(r'<img[^>]*>', caseSensitive: false), ' ')
      .replaceAll(RegExp(r'<[^>]+>'), ' ');
  source = html_parser.parseFragment(source).text ?? source;
  final lines = source
      .replaceAll('\u00a0', ' ')
      .split('\n')
      .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim());
  return lines.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

String _firstLineText(String html) {
  final breakIndex = html.indexOf(RegExp(r'<br\s*/?>', caseSensitive: false));
  final firstLine = breakIndex >= 0 ? html.substring(0, breakIndex) : html;
  return cleanText(
    firstLine
        .replaceAll(RegExp(r'<img\b[^>]*>', caseSensitive: false), ' ')
        .replaceAll(
          RegExp(r'<a\b[^>]*>[\s\S]*?</a>', caseSensitive: false),
          ' ',
        ),
  );
}

/// Analyse le HTML d'un guide PowerPyx (format tableau moderne ou ancien format).
ParsedGuide? parseGuideContent({
  required String slug,
  required String title,
  required String url,
  required String html,
}) {
  final entries = <GuideEntry>[];

  final tableRe = RegExp(
    r'<table[^>]*>([\s\S]*?)</table>',
    caseSensitive: false,
  );
  for (final table in tableRe.allMatches(html)) {
    final rows = RegExp(
      r'<tr[^>]*>([\s\S]*?)</tr>',
      caseSensitive: false,
    ).allMatches(table.group(1)!).map((match) => match.group(1)!).toList();
    var index = 0;
    while (index < rows.length) {
      final cells = RegExp(
        r'<t[dh][^>]*>([\s\S]*?)</t[dh]>',
        caseSensitive: false,
      ).allMatches(rows[index]).map((match) => match.group(1)!).toList();
      final isTrophyRow =
          cells.length == 3 &&
          RegExp(r'<img\b', caseSensitive: false).hasMatch(cells[0]) &&
          RegExp(r'<br\s*/?>', caseSensitive: false).hasMatch(cells[1]);
      if (!isTrophyRow) {
        index++;
        continue;
      }

      final parts = cells[1].split(RegExp(r'<br\s*/?>', caseSensitive: false));
      final name = cleanText(parts.first);
      if (name.isEmpty) {
        index++;
        continue;
      }
      final description = cleanText(parts.skip(1).join(' '));
      final typeMatch = RegExp(
        r'(platinum|gold|silver|bronze)',
        caseSensitive: false,
      ).firstMatch(cells[2]);

      var detailHtml = '';
      var nextIndex = index + 1;
      if (nextIndex < rows.length) {
        final nextCells = RegExp(
          r'<t[dh][^>]*>([\s\S]*?)</t[dh]>',
          caseSensitive: false,
        ).allMatches(rows[nextIndex]).map((match) => match.group(1)!).toList();
        if (nextCells.length == 1) {
          detailHtml = nextCells[0];
          nextIndex++;
        }
      }

      entries.add(
        GuideEntry(
          name: name,
          description: description,
          type: typeMatch?.group(1)?.toLowerCase(),
          solution: solutionToPlainText(detailHtml),
          videoIds: extractYouTubeIds(detailHtml),
        ),
      );
      index = nextIndex;
    }
  }

  if (entries.isEmpty) {
    entries.addAll(_parseLegacyGuide(html));
  }

  if (entries.isEmpty) return null;

  return ParsedGuide(
    slug: slug,
    title: cleanText(title).isEmpty ? slug : cleanText(title),
    url: url,
    entries: entries,
  );
}

List<GuideEntry> _parseLegacyGuide(String html) {
  final paragraphs = <({String html, String? trophyType, bool isHeading})>[];
  final paragraphRe = RegExp(r'<p\b[^>]*>[\s\S]*?</p>', caseSensitive: false);
  for (final match in paragraphRe.allMatches(html)) {
    final tag = match.group(0)!;
    final typeMatch = RegExp(
      r'Assets/Trophyguides/(platinum|gold|silver|bronze)\.(?:png|gif|jpe?g|webp)',
      caseSensitive: false,
    ).firstMatch(tag);
    paragraphs.add((
      html: tag,
      trophyType: typeMatch?.group(1)?.toLowerCase(),
      isHeading: RegExp(
        r'Assets/Headings/',
        caseSensitive: false,
      ).hasMatch(tag),
    ));
  }

  final entries = <GuideEntry>[];
  for (var index = 0; index < paragraphs.length; index++) {
    final header = paragraphs[index];
    if (header.trophyType == null) continue;

    final name = _firstLineText(header.html);
    if (name.isEmpty || name.length > 120) continue;

    final descMatch = RegExp(
      r'<em\b[^>]*>([\s\S]*?)</em>',
      caseSensitive: false,
    ).firstMatch(header.html);
    final description = descMatch == null ? '' : cleanText(descMatch.group(1));

    final pieces = <String>[];
    final emEnd = RegExp(
      r'</em>\s*(?:</span>)?',
      caseSensitive: false,
    ).firstMatch(header.html);
    if (emEnd != null) {
      pieces.add(header.html.substring(emEnd.end));
    } else {
      final breakMatch = RegExp(
        r'<br\s*/?>',
        caseSensitive: false,
      ).firstMatch(header.html);
      if (breakMatch != null) pieces.add(header.html.substring(breakMatch.end));
    }

    var nextIndex = index + 1;
    while (nextIndex < paragraphs.length) {
      final next = paragraphs[nextIndex];
      if (next.trophyType != null || next.isHeading) break;
      pieces.add(next.html);
      nextIndex++;
    }

    final detailHtml = pieces.join('\n');
    entries.add(
      GuideEntry(
        name: name,
        description: description,
        type: header.trophyType,
        solution: solutionToPlainText(detailHtml),
        videoIds: extractYouTubeIds(detailHtml),
      ),
    );
  }
  return entries;
}

/// Choisit parmi les candidats le guide qui couvre réellement les trophées du
/// jeu (un guide homonyme ou d'un autre épisode est écarté).
ParsedGuide? pickGuideForTrophies({
  required List<GuideCandidate> candidates,
  required List<Trophy> trophies,
}) {
  if (trophies.isEmpty) return null;
  final minimumMatches = math.max(2, (trophies.length * 0.25).ceil());

  ParsedGuide? best;
  var bestMatches = 0;
  var bestScore = 0.0;

  for (final candidate in candidates) {
    if (candidate.content.trim().isEmpty) continue;
    final parsed = parseGuideContent(
      slug: candidate.slug,
      title: candidate.title,
      url: candidate.url,
      html: candidate.content,
    );
    if (parsed == null) continue;

    final matches = matchGuideEntries(parsed.entries, trophies).length;
    if (matches < minimumMatches) continue;

    final isBetter =
        matches > bestMatches ||
        (matches == bestMatches && candidate.score > bestScore);
    if (isBetter) {
      best = parsed;
      bestMatches = matches;
      bestScore = candidate.score;
    }
  }
  return best;
}

/// Apparie les entrées du guide aux trophées du jeu. Les noms français et
/// anglais d'origine sont tous deux reconnus (guides anglophones ou français).
Map<String, GuideEntry> matchGuideEntries(
  List<GuideEntry> entries,
  List<Trophy> trophies,
) {
  final byName = <String, String>{};
  for (final trophy in trophies) {
    for (final value in [trophy.nameEn, trophy.name]) {
      if (value == null) continue;
      final key = normalizeTrophyName(value);
      if (key.isNotEmpty) byName.putIfAbsent(key, () => trophy.id);
    }
  }

  final matched = <String, GuideEntry>{};
  for (final entry in entries) {
    final trophyId = byName[normalizeTrophyName(entry.name)];
    if (trophyId != null) matched.putIfAbsent(trophyId, () => entry);
  }
  return matched;
}
