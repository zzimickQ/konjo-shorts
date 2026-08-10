import 'package:json_annotation/json_annotation.dart';

part 'session.g.dart';

@JsonSerializable()
class Session {
  final String id;
  final String token;
  final String userId;
  final String? ipAddress;
  final String? userAgent;
  final DateTime expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Session({
    required this.id,
    required this.token,
    required this.userId,
    this.ipAddress,
    this.userAgent,
    required this.expiresAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Session.fromJson(Map<String, dynamic> json) =>
      _$SessionFromJson(json);

  Map<String, dynamic> toJson() => _$SessionToJson(this);
}
