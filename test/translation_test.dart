import 'package:flutter_test/flutter_test.dart';
import 'package:trophy_tracker/features/guides/application/translation_service.dart';

void main() {
  group('splitForTranslation', () {
    test('ne découpe pas un texte court', () {
      expect(splitForTranslation('Bonjour le monde.'), ['Bonjour le monde.']);
    });

    test('coupe aux fins de phrase sous la limite', () {
      final line =
          'Première phrase assez longue pour compter dans le total. '
          'Deuxième phrase tout aussi longue que la première. '
          'Troisième phrase pour terminer ce texte.';
      final chunks = splitForTranslation(line, maxLength: 80);
      expect(chunks.length, greaterThan(1));
      expect(chunks.join(' '), line);
      for (final chunk in chunks) {
        expect(chunk.length, lessThanOrEqualTo(80));
      }
    });

    test('coupe par mots une phrase trop longue', () {
      final line = '${List.filled(20, 'mot').join(' ')}.';
      final chunks = splitForTranslation(line, maxLength: 25);
      expect(chunks.length, greaterThan(1));
      expect(chunks.join(' '), line);
      for (final chunk in chunks) {
        expect(chunk.length, lessThanOrEqualTo(25));
      }
    });
  });

  group('translationCacheKey', () {
    test('est stable et dépend du jeu, du trophée et du texte', () {
      const source = 'Earn all other trophies.';
      final first = translationCacheKey(
        gameSlug: 'astro-bot-ps5',
        trophyId: '1',
        source: source,
      );
      final same = translationCacheKey(
        gameSlug: 'astro-bot-ps5',
        trophyId: '1',
        source: source,
      );
      final otherTrophy = translationCacheKey(
        gameSlug: 'astro-bot-ps5',
        trophyId: '2',
        source: source,
      );
      final otherSource = translationCacheKey(
        gameSlug: 'astro-bot-ps5',
        trophyId: '1',
        source: 'Autre texte.',
      );

      expect(first, same);
      expect(first, startsWith('astro-bot-ps5|1|'));
      expect(first, isNot(otherTrophy));
      expect(first, isNot(otherSource));
    });
  });
}
