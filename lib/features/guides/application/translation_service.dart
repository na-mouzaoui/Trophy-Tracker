import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../../library/application/library_providers.dart';
import '../data/translation_repository.dart';

/// Moteur de traduction anglais → français.
abstract class LanguageTranslator {
  Future<String> translateToFrench(String text);

  Future<void> close();
}

/// Traduction sur l'appareil via ML Kit (fonctionne hors ligne une fois les
/// modèles téléchargés, ce qui est fait automatiquement au premier usage).
class MlKitTranslator implements LanguageTranslator {
  OnDeviceTranslator? _translator;

  OnDeviceTranslator _ensureTranslator() {
    return _translator ??= OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.english,
      targetLanguage: TranslateLanguage.french,
    );
  }

  @override
  Future<String> translateToFrench(String text) async {
    final translator = _ensureTranslator();
    final normalized = text.replaceAll('\r\n', '\n');
    final lines = normalized.split('\n');
    final translated = <String>[];

    for (final line in lines) {
      if (line.trim().isEmpty) {
        translated.add('');
        continue;
      }
      final rendered = await _translateLine(translator, line);
      translated.add(rendered.isEmpty ? line : rendered);
    }
    return translated.join('\n').trim();
  }

  Future<String> _translateLine(
    OnDeviceTranslator translator,
    String line,
  ) async {
    if (line.length <= _maxChunkLength) {
      return (await translator.translateText(line)).trim();
    }
    final result = <String>[];
    for (final chunk in splitForTranslation(line)) {
      final part = (await translator.translateText(chunk)).trim();
      result.add(part.isEmpty ? chunk : part);
    }
    return result.join(' ');
  }

  @override
  Future<void> close() async {
    final translator = _translator;
    _translator = null;
    await translator?.close();
  }
}

const _maxChunkLength = 900;

/// Découpe une ligne trop longue en morceaux traduisibles, de préférence en
/// fin de phrase, sans dépasser [_maxChunkLength] caractères.
List<String> splitForTranslation(
  String line, {
  int maxLength = _maxChunkLength,
}) {
  final text = line.trim();
  if (text.isEmpty) return const [];
  if (text.length <= maxLength) return [text];

  final sentences = RegExp(r'[^.!?]+[.!?]+(?:\s+|$)|[^.!?]+$')
      .allMatches(text)
      .map((match) => match.group(0)!)
      .toList();
  if (sentences.length <= 1) return _splitByWords(text, maxLength);

  final chunks = <String>[];
  var current = StringBuffer();
  for (final sentence in sentences) {
    final trimmedSentence = sentence.trim();
    if (trimmedSentence.isEmpty) continue;
    if (trimmedSentence.length > maxLength) {
      if (current.isNotEmpty) {
        chunks.add(current.toString());
        current = StringBuffer();
      }
      chunks.addAll(_splitByWords(trimmedSentence, maxLength));
      continue;
    }
    if (current.isNotEmpty &&
        current.length + 1 + trimmedSentence.length > maxLength) {
      chunks.add(current.toString());
      current = StringBuffer();
    }
    if (current.isNotEmpty) current.write(' ');
    current.write(trimmedSentence);
  }
  if (current.isNotEmpty) chunks.add(current.toString());
  return chunks;
}

List<String> _splitByWords(String text, int maxLength) {
  final words = text.split(RegExp(r'\s+'));
  final chunks = <String>[];
  var current = StringBuffer();
  for (final word in words) {
    if (word.isEmpty) continue;
    if (current.isNotEmpty && current.length + 1 + word.length > maxLength) {
      chunks.add(current.toString());
      current = StringBuffer();
    }
    if (current.isNotEmpty) current.write(' ');
    current.write(word);
  }
  if (current.isNotEmpty) chunks.add(current.toString());
  return chunks;
}

/// Empreinte stable du texte source (FNV-1a 64 bits tronquée à 63 bits).
String sourceFingerprint(String source) {
  var hash = 0xcbf29ce484222325;
  const prime = 0x100000001b3;
  const mask = 0x7fffffffffffffff;
  for (final unit in source.codeUnits) {
    hash ^= unit;
    hash = (hash * prime) & mask;
  }
  return hash.toRadixString(16);
}

String translationCacheKey({
  required String gameSlug,
  required String trophyId,
  required String source,
}) {
  return '$gameSlug|$trophyId|${sourceFingerprint(source)}';
}

final languageTranslatorProvider = Provider<LanguageTranslator>((ref) {
  final translator = MlKitTranslator();
  ref.onDispose(translator.close);
  return translator;
});

final translationServiceProvider = Provider<TranslationService>(
  (ref) => TranslationService(
    ref.watch(languageTranslatorProvider),
    TranslationRepository(ref.watch(appDatabaseProvider)),
  ),
);

/// Traduit les solutions en français et conserve le résultat en base locale.
class TranslationService {
  TranslationService(this._translator, this._repository);

  final LanguageTranslator _translator;
  final TranslationRepository _repository;

  final Map<String, String> _memory = {};
  final Map<String, Future<String>> _inflight = {};

  Future<String> translate({
    required String cacheKey,
    required String source,
  }) async {
    if (source.trim().isEmpty) return '';
    final known = _memory[cacheKey];
    if (known != null) return known;

    final cached = await _repository.get(cacheKey);
    if (cached != null) {
      _memory[cacheKey] = cached;
      return cached;
    }

    final pending = _inflight[cacheKey];
    if (pending != null) return pending;

    final future = _translateAndStore(cacheKey, source);
    _inflight[cacheKey] = future;
    try {
      return await future;
    } finally {
      _inflight.remove(cacheKey);
    }
  }

  Future<String> _translateAndStore(String cacheKey, String source) async {
    final translated = (await _translator.translateToFrench(source)).trim();
    if (translated.isEmpty) {
      throw const TranslationException('Traduction vide.');
    }
    _memory[cacheKey] = translated;
    await _repository.save(cacheKey, translated);
    return translated;
  }
}

class TranslationException implements Exception {
  const TranslationException(this.message);

  final String message;

  @override
  String toString() => message;
}
