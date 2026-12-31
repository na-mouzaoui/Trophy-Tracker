import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trophy_tracker/core/domain/guide.dart';
import 'package:trophy_tracker/core/network/powerpyx_parsers.dart';
import 'package:trophy_tracker/core/network/psntl_parsers.dart';
import 'package:trophy_tracker/core/network/psthc_parsers.dart';

String _fixture(String name) => File('test/fixtures/$name').readAsStringSync();

void main() {
  group('parsePsthcSearch', () {
    test('extrait les jeux et leur guide de la recherche réelle', () {
      final results = parsePsthcSearch(_fixture('psthc_search_astro_bot.html'));

      expect(results, isNotEmpty);
      final astro = results.firstWhere((r) => r.slug == 'astro-bot-ps5');
      expect(astro.title, 'Astro Bot');
      expect(astro.platform, 'PS5');
      expect(astro.totalTrophies, 63);
      expect(astro.guideUrl, 'https://www.psthc.fr/games/astro-bot-ps5/guide');
    });
  });

  group('parsePsthcDlcIds', () {
    test('relève les pages DLC liées au guide', () {
      final ids = parsePsthcDlcIds(
        _fixture('psthc_guide_astro_bot.html'),
        'astro-bot-ps5',
      );
      expect(ids, [1, 2, 3, 4]);
    });
  });

  group('parsePsthcGuideEntries', () {
    test('extrait les solutions françaises et vidéos du guide de base', () {
      final entries = parsePsthcGuideEntries(
        _fixture('psthc_guide_astro_bot.html'),
      );

      expect(entries.length, 44);
      final unforgettable = entries.firstWhere(
        (entry) => entry.name == 'Inoubliable !',
      );
      expect(unforgettable.type, 'silver');
      expect(unforgettable.description, contains('RAM'));
      expect(unforgettable.solution, contains('Nébuleuse du Gorille'));

      final fog = entries.firstWhere(
        (entry) => entry.name == 'Un robot dans la brume',
      );
      expect(fog.videoIds, contains('lFC8OgUNJkk'));
      expect(fog.solution, isNotEmpty);
    });

    test('extrait les trophées d’une page DLC', () {
      final entries = parsePsthcGuideEntries(
        _fixture('psthc_guide_astro_bot_dlc1.html'),
      );

      expect(entries.length, 6);
      final first = entries.first;
      expect(first.name, 'Sitôt perdus, sitôt retrouvés');
      expect(first.type, 'silver');
      expect(first.solution, isNotEmpty);
    });

    test('assemble le guide complet en français', () {
      final guide = buildPsthcGuide(
        slug: 'astro-bot-ps5',
        title: 'Astro Bot',
        url: 'https://www.psthc.fr/games/astro-bot-ps5/guide',
        pagesHtml: [
          _fixture('psthc_guide_astro_bot.html'),
          _fixture('psthc_guide_astro_bot_dlc1.html'),
        ],
      );

      expect(guide, isNotNull);
      expect(guide!.source, GuideSource.psthc);
      expect(guide.entries.length, 50);
    });
  });

  group('appariement PSTHC', () {
    test('apparie les entrées françaises aux trophées traduits', () {
      final game = parseGamePage(
        _fixture('psntl_game_astro_bot.html'),
        slug: 'astro-bot-ps5',
      )!;
      final payload = jsonDecode(
        _fixture('psntl_game_astro_bot_fr.json'),
      ) as Map<String, dynamic>;
      final french = applyFrenchTranslations(game, payload);
      final guide = buildPsthcGuide(
        slug: 'astro-bot-ps5',
        title: 'Astro Bot',
        url: 'https://www.psthc.fr/games/astro-bot-ps5/guide',
        pagesHtml: [
          _fixture('psthc_guide_astro_bot.html'),
          _fixture('psthc_guide_astro_bot_dlc1.html'),
        ],
      )!;

      final matched = matchGuideEntries(guide.entries, french.allTrophies);

      expect(matched.length, 50);
      expect(matched['2']?.solution, contains('Nébuleuse du Gorille'));
      expect(matched['44']?.solution, isNotEmpty);
    });
  });
}
