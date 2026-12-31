import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trophy_tracker/core/domain/guide.dart';
import 'package:trophy_tracker/core/domain/models.dart';
import 'package:trophy_tracker/core/network/powerpyx_parsers.dart';
import 'package:trophy_tracker/core/network/psntl_parsers.dart';

String _fixture(String name) => File('test/fixtures/$name').readAsStringSync();

void main() {
  group('rankGuideCandidates', () {
    test('choisit le guide du jeu parmi les résultats réels', () {
      final search = jsonDecode(
        _fixture('powerpyx_search_astro_bot.json'),
      ) as List<dynamic>;
      final candidates = [
        for (final raw in search) (raw as Map).cast<String, dynamic>(),
      ];

      final ranked = rankGuideCandidates(
        gameTitle: 'ASTRO BOT',
        platform: 'PS5',
        candidates: candidates,
      );

      expect(ranked, isNotEmpty);
      expect(ranked.first.slug, 'astro-bot-trophy-guide-roadmap');
    });

    test('écarte les guides d’une autre plateforme ou d’un autre jeu', () {
      final ranked = rankGuideCandidates(
        gameTitle: 'Test Game',
        platform: 'PS4',
        candidates: [
          {
            'slug': 'test-game-ps5-trophy-guide',
            'title': {'rendered': 'Test Game Trophy Guide'},
            'link': 'https://example.com',
            'content': {'rendered': ''},
          },
          {
            'slug': 'autre-jeu-trophy-guide',
            'title': {'rendered': 'Autre Jeu'},
            'link': 'https://example.com',
            'content': {'rendered': ''},
          },
        ],
      );

      expect(ranked, isEmpty);
    });
  });

  group('parseGuideContent', () {
    test('extrait les solutions et vidéos du guide moderne Astro Bot', () {
      final raw =
          (jsonDecode(
                _fixture('powerpyx_guide_astro_bot.json'),
              ) as List<dynamic>).first
              as Map<String, dynamic>;
      final content = raw['content'] as Map<String, dynamic>;
      final title = raw['title'] as Map<String, dynamic>;

      final guide = parseGuideContent(
        slug: 'astro-bot-trophy-guide-roadmap',
        title: '${title['rendered']}',
        url: '${raw['link']}',
        html: '${content['rendered']}',
      );

      expect(guide, isNotNull);
      expect(guide!.slug, 'astro-bot-trophy-guide-roadmap');
      expect(guide.title, contains('Astro Bot'));
      expect(guide.entries.length, greaterThanOrEqualTo(40));

      final platinum = guide.entries.firstWhere(
        (entry) => entry.name == 'Astro-nomical!',
      );
      expect(platinum.type, 'platinum');
      expect(platinum.solution, contains('Earn all other trophies'));

      final strike = guide.entries.firstWhere(
        (entry) => entry.name == 'Strike A Pose!',
      );
      expect(strike.videoIds, contains('k66LNdADK5I'));
      expect(strike.solution, contains('Crash Site'));

      final golden = guide.entries.firstWhere(
        (entry) => entry.name == 'The Golden Bot',
      );
      expect(golden.type, 'gold');
      expect(golden.solution, isNotEmpty);
    });

    test('extrait les solutions du guide ancien format Bloodborne', () {
      final guide = parseGuideContent(
        slug: 'bloodborne-trophy-guide',
        title: 'Bloodborne',
        url: 'https://www.powerpyx.com/bloodborne-trophy-guide/',
        html: _fixture('powerpyx_guide_bloodborne.html'),
      );

      expect(guide, isNotNull);
      expect(guide!.entries.length, greaterThanOrEqualTo(20));
      final entry = guide.entries.first;
      expect(entry.name, isNotEmpty);
      expect(entry.solution, isNotEmpty);
    });

    test('renvoie null quand aucun trophée n’est trouvé', () {
      expect(
        parseGuideContent(
          slug: 'x',
          title: 'x',
          url: '',
          html: '<html><body>Rien</body></html>',
        ),
        isNull,
      );
    });
  });

  group('pickGuideForTrophies', () {
    test('écarte un guide homonyme qui ne couvre pas les trophées', () {
      final game = parseGamePage(
        _fixture('psntl_game_astro_bot.html'),
        slug: 'astro-bot-ps5',
      )!;
      final raw =
          (jsonDecode(
                _fixture('powerpyx_guide_astro_bot.json'),
              ) as List<dynamic>).first
              as Map<String, dynamic>;
      final content = '${(raw['content'] as Map<String, dynamic>)['rendered']}';
      const realUrl =
          'https://www.powerpyx.com/astro-bot-trophy-guide-roadmap/';
      const decoyHtml =
          '<table><tr><td><img src="x.png" /></td>'
          '<td>Un autre trophée<br />Description</td><td>Bronze</td></tr>'
          '<tr><td colspan="3">Solution sans rapport.</td></tr></table>';

      final real = GuideCandidate(
        slug: 'astro-bot-trophy-guide-roadmap',
        url: realUrl,
        title: 'Astro Bot Trophy Guide & Roadmap',
        content: content,
        score: 0.6,
        coverage: 1,
        extra: 0,
      );
      final decoy = const GuideCandidate(
        slug: 'astro-bot-decoy',
        url: 'https://www.powerpyx.com/astro-bot-decoy/',
        title: 'Astro Bot Decoy',
        content: decoyHtml,
        score: 0.95,
        coverage: 1,
        extra: 0,
      );

      final picked = pickGuideForTrophies(
        candidates: [decoy, real],
        trophies: game.allTrophies,
      );
      expect(picked?.slug, 'astro-bot-trophy-guide-roadmap');

      expect(
        pickGuideForTrophies(candidates: [decoy], trophies: game.allTrophies),
        isNull,
      );
    });
  });

  group('matchGuideEntries', () {
    test('apparie par nom anglais normalisé', () {
      const entries = [
        GuideEntry(
          name: 'Astro-nomical!',
          description: '',
          type: 'platinum',
          solution: 'S1',
          videoIds: [],
        ),
        GuideEntry(
          name: 'The Golden Bot',
          description: '',
          type: 'gold',
          solution: 'S2',
          videoIds: [],
        ),
      ];
      const trophies = [
        Trophy(
          id: '1',
          name: 'Astro-nomique !',
          nameEn: 'Astro-nomical!',
          description: '',
          type: TrophyType.platinum,
        ),
        Trophy(
          id: '15',
          name: 'Il est bo le robot',
          nameEn: 'The Golden Bot',
          description: '',
          type: TrophyType.gold,
        ),
      ];

      final matched = matchGuideEntries(entries, trophies);
      expect(matched['1']?.solution, 'S1');
      expect(matched['15']?.solution, 'S2');
    });

    test('normalise les noms (accents, trademark, alias orthographiques)', () {
      expect(normalizeTrophyName('Cœur de la Forêt™'), 'coeur de la foret');
      expect(normalizeTrophyName('Colour & Honour'), 'color and honor');
    });
  });
}
