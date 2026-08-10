import 'package:json_annotation/json_annotation.dart';

part 'episode.g.dart';

@JsonSerializable()
class Episode {
  final String id;
  final int number;
  final String title;
  final String? description;
  final int duration;
  final bool isFree;
  final bool unlocked;
  final String hlsUrl;
  final String? thumbnailUrl;

  const Episode({
    required this.id,
    required this.number,
    required this.title,
    this.description,
    required this.duration,
    required this.isFree,
    required this.unlocked,
    required this.hlsUrl,
    this.thumbnailUrl,
  });

  factory Episode.fromJson(Map<String, dynamic> json) =>
      _$EpisodeFromJson(json);

  Map<String, dynamic> toJson() => _$EpisodeToJson(this);
}
