import 'package:html/parser.dart' as html_parser;

import '../domain/models.dart';

/// Décode les entités HTML, retire les balises et normalise les espaces.
String cleanText(String? value) {
  if (value == null || value.isEmpty) return '';
  final text = html_parser.parseFragment(value).text ?? value;
  return text
      .replaceAll('\u00a0', ' ')
      .replaceAll('\u202f', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// Le champ `platform` de l'autocomplete PSNTL est un masque de bits :
/// 1 = PS3, 2 = PS Vita, 4 = PS4, 8 = PS5, 16 = PC.
String? platformFromMask(int mask, String slug) {
  final hasPs5 = mask & 8 != 0;
  final hasPs4 = mask & 4 != 0;
  if (!hasPs4 && !hasPs5) return null;
  if (hasPs4 && hasPs5) return RegExp(r'-ps4$').hasMatch(slug) ? 'PS4' : 'PS5';
  return hasPs5 ? 'PS5' : 'PS4';
}

/// Transforme la réponse de `/game/autocomplete` en résultats normalisés.
/// Ne garde que PS4/PS5, déduplique par titre + plateforme (version la plus
/// jouée conservée) et ignore les jeux sans trophée.
List<GameSearchResult> parseAutocomplete(Map<String, dynamic> payload) {
  if (payload['success'] != true || payload['data'] is! List) return const [];

  int toInt(Object? value) => int.tryParse('${value ?? ''}') ?? 0;

  final byKey = <String, GameSearchResult>{};
  for (final raw in payload['data'] as List<dynamic>) {
    if (raw is! Map) continue;
    final slug = '${raw['sort_title'] ?? ''}'.trim();
    if (slug.isEmpty) continue;

    final platform = platformFromMask(toInt(raw['platform']), slug);
    if (platform == null) continue;

    final total =
        toInt(raw['platinum']) +
        toInt(raw['gold']) +
        toInt(raw['silver']) +
        toInt(raw['bronze']);
    if (total == 0) continue;

    final title = cleanText('${raw['display_title'] ?? slug}');
    final players = int.tryParse('${raw['num_played'] ?? ''}');
    final result = GameSearchResult(
      slug: slug,
      title: title.isEmpty ? slug : title,
      platform: platform,
      image: raw['image'] is String ? raw['image'] as String : null,
      trophyCount: total,
      players: players,
    );

    final key = '$platform|${result.title.toLowerCase()}';
    final existing = byKey[key];
    if (existing == null || (result.players ?? 0) > (existing.players ?? 0)) {
      byKey[key] = result;
    }
  }

  return byKey.values.toList();
}

const _typeByIndex = [
  TrophyType.bronze,
  TrophyType.silver,
  TrophyType.gold,
  TrophyType.platinum,
];

/// Analyse la page `/game/view/{slug}` de PSN Trophy Leaders.
/// Renvoie null si la page n'est pas un jeu PS4/PS5 exploitable.
GameDetail? parseGamePage(String html, {String? slug}) {
  final document = html_parser.parse(html);

  final platformEl = document.querySelector('div.platformlabel');
  String? platform;
  if (platformEl != null) {
    if (platformEl.classes.contains('ps5')) platform = 'PS5';
    if (platformEl.classes.contains('ps4')) platform = 'PS4';
  }
  if (platform == null) return null;

  final title = cleanText(document.querySelector('#gametitle')?.text);
  if (title.isEmpty) return null;

  final image = document.querySelector('img.gameImage')?.attributes['src'];

  final groupOrder = <String>['base'];
  final groupNames = <String, String>{'base': 'Jeu de base'};
  final groupIsDlc = <String, bool>{'base': false};
  final groupTrophies = <String, List<Trophy>>{'base': []};
  var currentGroup = 'base';

  for (final row in document.querySelectorAll('tr')) {
    if (row.querySelector('.dlc_header') != null) {
      final dlcTitleEl = row.querySelector('[id^="dlctitle"]');
      if (dlcTitleEl != null) {
        final number = dlcTitleEl.id.replaceFirst('dlctitle', '');
        final key = 'dlc-$number';
        if (!groupTrophies.containsKey(key)) {
          groupOrder.add(key);
          groupNames[key] = cleanText(dlcTitleEl.text);
          groupIsDlc[key] = true;
          groupTrophies[key] = [];
        }
        currentGroup = key;
      } else {
        currentGroup = 'base';
      }
      continue;
    }

    final classList = row.classes.join(' ');
    final typeMatch = RegExp(r'trophyvalue(\d)').firstMatch(classList);
    if (typeMatch == null) continue;

    final anchor = row.querySelector('a[id^="trophytitle"]');
    if (anchor == null) continue;

    final name = cleanText(anchor.text);
    final typeIndex = int.tryParse(typeMatch.group(1)!) ?? 0;
    final id = anchor.id.replaceFirst('trophytitle', '');
    final description = cleanText(
      row.querySelector('[id^="trophydescription"]')?.text,
    );
    final icon = row.querySelector('img.trophy-image')?.attributes['src'];
    final rarityText = row.querySelector('td.sony_percent_earned')?.text.trim();
    final rarity = rarityText == null ? null : double.tryParse(rarityText);

    groupTrophies[currentGroup]!.add(
      Trophy(
        id: id,
        name: name,
        nameEn: name,
        description: description,
        type: _typeByIndex[typeIndex.clamp(0, 3)],
        icon: icon,
        hidden: row.classes.contains('spoiler'),
        rarity: rarity,
      ),
    );
  }

  final groups = <TrophyGroup>[];
  for (final key in groupOrder) {
    final trophies = groupTrophies[key]!;
    if (trophies.isEmpty) continue;
    groups.add(
      TrophyGroup(
        id: key,
        name: groupNames[key]!,
        isDlc: groupIsDlc[key]!,
        trophies: trophies,
      ),
    );
  }
  if (groups.isEmpty) return null;

  return GameDetail(
    slug: slug ?? '',
    title: title,
    platform: platform,
    image: image,
    groups: groups,
  );
}

/// Applique la traduction française (`/game/getTranslatedGameData`) à un jeu.
GameDetail applyFrenchTranslations(
  GameDetail game,
  Map<String, dynamic> payload,
) {
  final data = payload['data'];
  if (payload['success'] != true || data is! Map) return game;

  final titles = <String, Map<dynamic, dynamic>>{};
  if (data['trophies'] is List) {
    for (final raw in data['trophies'] as List<dynamic>) {
      if (raw is Map && raw['trophy_id'] != null) {
        titles['${raw['trophy_id']}'] = raw;
      }
    }
  }

  final dlcNames = <String, String>{};
  if (data['dlc'] is List) {
    for (final raw in data['dlc'] as List<dynamic>) {
      if (raw is Map && raw['group_id'] != null) {
        final name = cleanText('${raw['title'] ?? ''}');
        if (name.isNotEmpty) dlcNames['${raw['group_id']}'] = name;
      }
    }
  }

  final translatedTitle = cleanText('${data['game_title'] ?? ''}');
  final groups = game.groups.map((group) {
    var groupName = group.name;
    if (group.isDlc && group.id.startsWith('dlc-')) {
      groupName = dlcNames[group.id.substring(4)] ?? groupName;
    } else if (!group.isDlc) {
      groupName = 'Jeu de base';
    }

    final trophies = group.trophies.map((trophy) {
      final translated = titles[trophy.id];
      if (translated == null) return trophy;
      final name = cleanText('${translated['title'] ?? ''}');
      final description = cleanText(
        '${translated['description'] ?? trophy.description}',
      );
      return Trophy(
        id: trophy.id,
        name: name.isEmpty ? trophy.name : name,
        nameEn: trophy.nameEn ?? trophy.name,
        description: description.isEmpty ? trophy.description : description,
        type: trophy.type,
        icon: trophy.icon,
        hidden: trophy.hidden,
        rarity: trophy.rarity,
      );
    }).toList();

    return TrophyGroup(
      id: group.id,
      name: groupName,
      isDlc: group.isDlc,
      trophies: trophies,
    );
  }).toList();

  return GameDetail(
    slug: game.slug,
    title: translatedTitle.isEmpty ? game.title : translatedTitle,
    platform: game.platform,
    image: game.image,
    groups: groups,
  );
}
