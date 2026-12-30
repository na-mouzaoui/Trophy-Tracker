import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models.dart';
import 'psntl_parsers.dart';

final psntlClientProvider = Provider<PsntlClient>((ref) => PsntlClient());

class PsntlException implements Exception {
  const PsntlException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Accès direct aux pages publiques de PSN Trophy Leaders.
class PsntlClient {
  PsntlClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 25),
              headers: {'User-Agent': 'TrophyTracker/0.1 (Android)'},
            ),
          );

  final Dio _dio;

  static const _base = 'https://psntrophyleaders.com';

  Future<List<GameSearchResult>> search(String query) async {
    try {
      final response = await _dio.post<String>(
        '$_base/game/autocomplete',
        data: {'search_char': query},
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          responseType: ResponseType.plain,
          headers: {'X-Requested-With': 'XMLHttpRequest'},
        ),
      );
      final payload = _asMap(jsonDecode(response.data ?? '{}'));
      return payload == null ? const [] : parseAutocomplete(payload);
    } on DioException catch (error) {
      throw PsntlException(_messageFor(error));
    } on FormatException {
      throw const PsntlException(
        'Réponse inattendue de la source des trophées.',
      );
    }
  }

  Future<GameDetail> fetchGame(String slug, {String lang = 'fr'}) async {
    final GameDetail parsed;
    try {
      final response = await _dio.get<String>(
        '$_base/game/view/$slug',
        options: Options(responseType: ResponseType.plain),
      );
      final game = parseGamePage(response.data ?? '', slug: slug);
      if (game == null) {
        throw const PsntlException(
          'Ce jeu est introuvable ou non pris en charge.',
        );
      }
      parsed = game;
    } on DioException catch (error) {
      throw PsntlException(_messageFor(error));
    }

    if (lang != 'fr') return parsed;

    try {
      final response = await _dio.post<String>(
        '$_base/game/getTranslatedGameData',
        data: {'lang': '2', 'game_id': slug},
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          responseType: ResponseType.plain,
          headers: {'X-Requested-With': 'XMLHttpRequest'},
        ),
      );
      final payload = _asMap(jsonDecode(response.data ?? '{}'));
      if (payload != null) return applyFrenchTranslations(parsed, payload);
    } catch (_) {
      // Traduction indisponible : on garde les textes anglais de la page.
    }
    return parsed;
  }

  Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.cast<String, dynamic>();
    return null;
  }

  String _messageFor(DioException error) {
    if (error.response?.statusCode == 404) {
      return 'Ce jeu est introuvable.';
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return 'Impossible de joindre la source des trophées. Vérifie ta connexion.';
      default:
        return 'La source des trophées n’a pas pu répondre. Réessaie dans un instant.';
    }
  }
}
