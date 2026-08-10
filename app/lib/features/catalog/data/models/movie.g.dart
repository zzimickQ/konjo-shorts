// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Movie _$MovieFromJson(Map<String, dynamic> json) => Movie(
  id: json['id'] as String,
  title: json['title'] as String,
  tagline: json['tagline'] as String?,
  description: json['description'] as String,
  genre: json['genre'] as String,
  year: (json['year'] as num).toInt(),
  rating: (json['rating'] as num).toDouble(),
  duration: (json['duration'] as num).toInt(),
  price: (json['price'] as num).toInt(),
  posterUrl: json['posterUrl'] as String,
  backdropUrl: json['backdropUrl'] as String?,
  featured: json['featured'] as bool,
  episodeCount: (json['episodeCount'] as num).toInt(),
  purchased: json['purchased'] as bool,
  episodes: (json['episodes'] as List<dynamic>?)
      ?.map((e) => Episode.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$MovieToJson(Movie instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'tagline': instance.tagline,
  'description': instance.description,
  'genre': instance.genre,
  'year': instance.year,
  'rating': instance.rating,
  'duration': instance.duration,
  'price': instance.price,
  'posterUrl': instance.posterUrl,
  'backdropUrl': instance.backdropUrl,
  'featured': instance.featured,
  'episodeCount': instance.episodeCount,
  'purchased': instance.purchased,
  'episodes': instance.episodes,
};
