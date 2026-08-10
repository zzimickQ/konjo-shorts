// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'episode.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Episode _$EpisodeFromJson(Map<String, dynamic> json) => Episode(
  id: json['id'] as String,
  number: (json['number'] as num).toInt(),
  title: json['title'] as String,
  description: json['description'] as String?,
  duration: (json['duration'] as num).toInt(),
  isFree: json['isFree'] as bool,
  unlocked: json['unlocked'] as bool,
  hlsUrl: json['hlsUrl'] as String,
  thumbnailUrl: json['thumbnailUrl'] as String?,
);

Map<String, dynamic> _$EpisodeToJson(Episode instance) => <String, dynamic>{
  'id': instance.id,
  'number': instance.number,
  'title': instance.title,
  'description': instance.description,
  'duration': instance.duration,
  'isFree': instance.isFree,
  'unlocked': instance.unlocked,
  'hlsUrl': instance.hlsUrl,
  'thumbnailUrl': instance.thumbnailUrl,
};
