import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/guide.dart';
import '../domain/models.dart';
import 'powerpyx_parsers.dart';

final powerPyxClientProvider = Provider<PowerPyxClient>(
  (ref) => PowerPyxClient(),
);

class GuideException implements Exception {
  const GuideException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Accès à l'API WordPress publique de PowerPyx pour les guides de trophées.
class PowerPyxClient {
  PowerPyxClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 45),
              headers: {'User-Agent': 'TrophyTracker/0.1 (Android)'},
            ),
          );

  final Dio _dio;

  static const _base = 'https://www.powerpyx.com';

  /// Cherche le guide du jeu, vérifie qu'il correspond aux trophées et renvoie
  /// ses entrées analysées, ou null si aucun guide ne convient.
  Future<ParsedGuide?> findGuide({
    required String gameTitle,
    required String platform,
    required List<Trophy> trophies,
  }) async {
    try {
      final response = await _dio.get<String>(
        '$_base/wp-json/wp/v2/posts',
        queryParameters: {
          'search': '$gameTitle trophy guide',
          'orderby': 'relevance',
          'per_page': 5,
        },
        options: Options(responseType: ResponseType.plain),
      );
      final decoded = jsonDecode(response.data ?? '[]');
      if (decoded is! List) return null;
      final candidates = [
        for (final raw in decoded)
          if (raw is Map) raw.cast<String, dynamic>(),
      ];
      final ranked = rankGuideCandidates(
        gameTitle: gameTitle,
        platform: platform,
        candidates: candidates,
      );
      if (ranked.isEmpty) return null;

      final resolved = <GuideCandidate>[];
      for (final candidate in ranked) {
        if (candidate.content.trim().isNotEmpty) {
          resolved.add(candidate);
          continue;
        }
        final full = await _withFullContent(candidate);
        if (full != null) resolved.add(full);
      }

      return pickGuideForTrophies(candidates: resolved, trophies: trophies);
    } on DioException catch (error) {
      throw GuideException(_messageFor(error));
    } on FormatException {
      throw const GuideException('Réponse inattendue de la source des guides.');
    }
  }

  Future<GuideCandidate?> _withFullContent(GuideCandidate candidate) async {
    final response = await _dio.get<String>(
      '$_base/wp-json/wp/v2/posts',
      queryParameters: {'slug': candidate.slug},
      options: Options(responseType: ResponseType.plain),
    );
    final decoded = jsonDecode(response.data ?? '[]');
    if (decoded is! List || decoded.isEmpty || decoded.first is! Map) {
      return null;
    }
    final raw = (decoded.first as Map).cast<String, dynamic>();
    final contentRaw = raw['content'];
    final content = contentRaw is Map
        ? '${contentRaw['rendered'] ?? ''}'
        : '${raw['content'] ?? ''}';
    return GuideCandidate(
      slug: candidate.slug,
      url: candidate.url,
      title: candidate.title,
      content: content,
      score: candidate.score,
      coverage: candidate.coverage,
      extra: candidate.extra,
    );
  }

  String _messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return 'Impossible de joindre la source des guides.';
      default:
        return 'La source des guides n’a pas pu répondre.';
    }
  }
}
