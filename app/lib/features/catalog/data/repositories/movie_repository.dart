import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import '../models/movie.dart';

class MovieRepository {
  final Dio _dio;

  MovieRepository(this._dio);

  Future<List<Movie>> getMovies() async {
    final response = await _dio.get<List<dynamic>>('/api/movies');
    final data = response.data;
    if (data == null) {
      return const [];
    }
    return data
        .map((e) => Movie.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<Movie> getMovie(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/movies/$id');
    return Movie.fromJson(response.data!);
  }

  Future<void> purchase(String id) async {
    await _dio.post<void>('/api/movies/$id/purchase');
  }

  /// Resolves a server-relative media path to an absolute URL.
  static String absoluteMediaUrl(String path) {
    if (path.startsWith('http')) {
      return path;
    }
    return '${AppConfig.apiBaseUrl}$path';
  }
}
