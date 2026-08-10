import 'package:json_annotation/json_annotation.dart';

import 'session.dart';
import 'user.dart';

part 'session_response.g.dart';

@JsonSerializable()
class SessionResponse {
  final Session session;
  final User user;

  const SessionResponse({required this.session, required this.user});

  factory SessionResponse.fromJson(Map<String, dynamic> json) =>
      _$SessionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SessionResponseToJson(this);
}
