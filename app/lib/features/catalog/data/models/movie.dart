import 'package:json_annotation/json_annotation.dart';

import 'episode.dart';

part 'movie.g.dart';

@JsonSerializable()
class Movie {
  final String id;
  final String title;
  final String? tagline;
  final String description;
  final String genre;
  final int year;
  final double rating;
  final int duration;
  final int price;
  final String posterUrl;
  final String? backdropUrl;
  final bool featured;
  final int episodeCount;
  final bool purchased;
  final List<Episode>? episodes;

  const Movie({
    required this.id,
    required this.title,
    this.tagline,
    required this.description,
    required this.genre,
    required this.year,
    required this.rating,
    required this.duration,
    required this.price,
    required this.posterUrl,
    this.backdropUrl,
    required this.featured,
    required this.episodeCount,
    required this.purchased,
    this.episodes,
  });

  factory Movie.fromJson(Map<String, dynamic> json) => _$MovieFromJson(json);

  Map<String, dynamic> toJson() => _$MovieToJson(this);

  bool get isUnlocked => purchased || (episodes?.isNotEmpty ?? false);
}
