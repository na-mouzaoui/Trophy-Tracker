import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/guide.dart';
import '../domain/models.dart';
import 'powerpyx_client.dart';
import 'powerpyx_parsers.dart';
import 'psthc_parsers.dart';

final psthcClientProvider = Provider<PsthcClient>((ref) => PsthcClient());

/// Accès aux guides de trophées français de PSTHC.
class PsthcClient {
  PsthcClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 40),
              headers: {
                'User-Agent': 'TrophyTracker/0.1 (Android)',
                'Accept-Language': 'fr-FR,fr;q=0.9',
              },
            ),
          );

  final Dio _dio;

  static const _base = 'https://www.psthc.fr';
  static const _maxCandidates = 3;
  static const _maxDlcPages = 20;

  /// Cherche le guide PSTHC du jeu, vérifie qu'il correspond aux trophées et
  /// renvoie ses entrées analysées, ou null si aucun guide ne convient.
  Future<ParsedGuide?> findGuide({
    required String gameTitle,
    required String platform,
    required List<Trophy> trophies,
  }) async {
    try {
      final response = await _dio.get<String>(
        '$_base/search',
        queryParameters: {'q': gameTitle},
        options: Options(responseType: ResponseType.plain),
      );
      final results = parsePsthcSearch(response.data ?? '')
          .where((result) => result.guideUrl != null)
          .toList();

      final ranked = <({PsthcSearchResult result, double score, int extra})>[];
      for (final result in results) {
        final scoring = scoreGuideSlug(
          gameTitle: gameTitle,
          platform: platform,
          slug: result.slug,
        );
        if (scoring.coverage < 0.6 || scoring.score < 0.55) continue;
        ranked.add((
          result: result,
          score: scoring.score,
          extra: scoring.extra,
        ));
      }
      ranked.sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        if (byScore != 0) return byScore;
        final byExtra = a.extra.compareTo(b.extra);
        if (byExtra != 0) return byExtra;
        return a.result.slug.length.compareTo(b.result.slug.length);
      });
      if (ranked.isEmpty) return null;

      final minimumMatches = math.max(2, (trophies.length * 0.25).ceil());
      for (final candidate in ranked.take(_maxCandidates)) {
        final guide = await _fetchGuide(
          candidate.result,
          trophies: trophies,
          minimumMatches: minimumMatches,
        );
        if (guide != null) return guide;
      }
      return null;
    } on DioException catch (error) {
      throw GuideException(_messageFor(error));
    }
  }

  Future<ParsedGuide?> _fetchGuide(
    PsthcSearchResult candidate, {
    required List<Trophy> trophies,
    required int minimumMatches,
  }) async {
    final baseHtml = await _getText(candidate.guideUrl!);
    if (baseHtml == null) return null;

    final pages = <String>[baseHtml];
    final dlcIds = parsePsthcDlcIds(baseHtml, candidate.slug);
    for (final id in dlcIds.take(_maxDlcPages)) {
      final html = await _getText(
        '$_base/games/${candidate.slug}/guide/dlc/$id',
      );
      if (html != null) pages.add(html);
    }

    final guide = buildPsthcGuide(
      slug: candidate.slug,
      title: candidate.title,
      url: candidate.guideUrl!,
      pagesHtml: pages,
    );
    if (guide == null) return null;

    final matches = matchGuideEntries(guide.entries, trophies).length;
    return matches >= minimumMatches ? guide : null;
  }

  Future<String?> _getText(String url) async {
    try {
      final response = await _dio.get<String>(
        url,
        options: Options(responseType: ResponseType.plain),
      );
      return response.data;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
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
