import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trophy_tracker/core/domain/models.dart';
import 'package:trophy_tracker/core/network/psntl_parsers.dart';

String _fixture(String name) => File('test/fixtures/$name').readAsStringSync();

void main() {
  group('platformFromMask', () {
    test('décode le masque de plateformes PSNTL', () {
      expect(platformFromMask(4, 'jeu-ps4'), 'PS4');
      expect(platformFromMask(8, 'jeu-ps5'), 'PS5');
      expect(platformFromMask(24, 'jeu-ps5'), 'PS5'); // PS5 + PC
      expect(platformFromMask(20, 'jeu-ps4'), 'PS4'); // PS4 + PC
      expect(platformFromMask(12, 'jeu-ps4'), 'PS4'); // PS4 + PS5
      expect(platformFromMask(12, 'jeu-ps5'), 'PS5');
      expect(platformFromMask(16, 'jeu-pc'), isNull);
      expect(platformFromMask(1, 'jeu-ps3'), isNull);
      expect(platformFromMask(2, 'jeu-vita'), isNull);
    });
  });

  group('parseAutocomplete', () {
    test('lit la fixture réelle de la recherche « astro bot »', () {
      final payload = jsonDecode(
        _fixture('psntl_search_astro_bot.json'),
      ) as Map<String, dynamic>;
      final results = parseAutocomplete(payload);

      expect(results, isNotEmpty);
      final astro = results.firstWhere((r) => r.slug == 'astro-bot-ps5');
      expect(astro.platform, 'PS5');
      expect(astro.trophyCount, 63);
      expect(astro.image, contains('np.sentl.com'));
      expect(
        results.every((r) => r.platform == 'PS4' || r.platform == 'PS5'),
        isTrue,
      );
    });

    test(
      'filtre les plateformes, déduplique et garde la version la plus jouée',
      () {
        final payload = <String, dynamic>{
          'success': true,
          'data': [
            {
              'platform': 1,
              'sort_title': 'ps3-game',
              'display_title': 'PS3 Game',
              'platinum': 1,
              'gold': 1,
              'silver': 1,
              'bronze': 1,
            },
            {
              'platform': 2,
              'sort_title': 'vita-game',
              'display_title': 'Vita Game',
              'platinum': 1,
              'gold': 0,
              'silver': 0,
              'bronze': 0,
            },
            {
              'platform': 16,
              'sort_title': 'pc-game',
              'display_title': 'PC Game',
              'platinum': 1,
              'gold': 0,
              'silver': 0,
              'bronze': 0,
            },
            {
              'platform': 24,
              'sort_title': 'dup-low-ps5',
              'display_title': 'Same &amp; Game',
              'platinum': 0,
              'gold': 1,
              'silver': 2,
              'bronze': 3,
              'num_played': '50',
              'image': 'low.png',
            },
            {
              'platform': '24',
              'sort_title': 'dup-high-ps5',
              'display_title': 'Same & Game',
              'platinum': 0,
              'gold': 1,
              'silver': 2,
              'bronze': 3,
              'num_played': '900',
              'image': 'high.png',
            },
            {
              'platform': 20,
              'sort_title': 'other-ps4',
              'display_title': 'Same & Game',
              'platinum': 0,
              'gold': 0,
              'silver': 1,
              'bronze': 0,
              'num_played': '10',
            },
            {
              'platform': 4,
              'sort_title': 'no-trophies',
              'display_title': 'No Trophies',
              'platinum': 0,
              'gold': 0,
              'silver': 0,
              'bronze': 0,
            },
          ],
        };

        final results = parseAutocomplete(payload);
        expect(results, hasLength(2));

        final ps5 = results.firstWhere((r) => r.platform == 'PS5');
        expect(ps5.slug, 'dup-high-ps5');
        expect(ps5.title, 'Same & Game');
        expect(ps5.trophyCount, 6);
        expect(ps5.players, 900);
        expect(ps5.image, 'high.png');

        final ps4 = results.firstWhere((r) => r.platform == 'PS4');
        expect(ps4.slug, 'other-ps4');
      },
    );
  });

  group('parseGamePage', () {
    test('lit la fixture réelle d’ASTRO BOT (PS5)', () {
      final game = parseGamePage(
        _fixture('psntl_game_astro_bot.html'),
        slug: 'astro-bot-ps5',
      );

      expect(game, isNotNull);
      expect(game!.title, 'ASTRO BOT');
      expect(game.platform, 'PS5');
      expect(game.slug, 'astro-bot-ps5');
      expect(game.totalTrophies, 63);
      expect(game.groups, hasLength(5));
      expect(game.groups.first.id, 'base');
      expect(game.groups.first.trophies, hasLength(44));
      expect(game.groups[1].id, 'dlc-1');
      expect(game.groups[1].isDlc, isTrue);
      expect(game.groups[1].trophies, hasLength(6));
      expect(game.groups.map((g) => g.trophies.length), [44, 6, 3, 5, 5]);

      final all = game.allTrophies;
      expect(all.where((t) => t.hidden), hasLength(9));

      final first = all.first;
      expect(first.id, '1');
      expect(first.type, TrophyType.platinum);
      expect(first.rarity, 13.7);
      expect(first.name, 'Astro-nomical!');
      expect(first.description, contains('Earned all Trophies'));
      expect(first.icon, contains('np.sentl.com'));

      final secret = all.firstWhere((t) => t.id == '15');
      expect(secret.hidden, isTrue);
      expect(secret.type, TrophyType.gold);
      expect(secret.name, 'The Golden Bot');
    });

    test('renvoie null pour une page non reconnue', () {
      expect(parseGamePage('<html><body>Rien ici</body></html>'), isNull);
    });
  });

  group('applyFrenchTranslations', () {
    test('traduit le titre, les groupes DLC et les trophées', () {
      final game = parseGamePage(
        _fixture('psntl_game_astro_bot.html'),
        slug: 'astro-bot-ps5',
      )!;
      final payload = jsonDecode(
        _fixture('psntl_game_astro_bot_fr.json'),
      ) as Map<String, dynamic>;

      final translated = applyFrenchTranslations(game, payload);

      expect(translated.title, 'ASTRO BOT');
      expect(translated.groups.first.name, 'Jeu de base');
      expect(translated.groups[1].name, 'ASTRO BOT [CIRCUIT STELLAIRE]');
      expect(translated.groups[1].id, 'dlc-1');
      expect(translated.totalTrophies, 63);

      final first = translated.allTrophies.first;
      expect(first.name, 'Astro-nomique !');
      expect(first.description, contains('Vous avez obtenu tous les trophées'));

      final secret = translated.allTrophies.firstWhere((t) => t.id == '15');
      expect(secret.name, 'Il est bo le robot');
      expect(secret.hidden, isTrue);
      expect(secret.type, TrophyType.gold);
    });

    test('ignore une réponse invalide', () {
      final game = parseGamePage(
        _fixture('psntl_game_astro_bot.html'),
        slug: 'astro-bot-ps5',
      )!;
      final unchanged = applyFrenchTranslations(game, const {'success': false});
      expect(unchanged.allTrophies.first.name, 'Astro-nomical!');
    });
  });
}
