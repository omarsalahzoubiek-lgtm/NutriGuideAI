// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'return_to_system.g.dart';

@JsonSerializable()
class ReturnToSystem {
  const ReturnToSystem({
    required this.startDate,
  });
  
  factory ReturnToSystem.fromJson(Map<String, Object?> json) => _$ReturnToSystemFromJson(json);
  
  @JsonKey(name: 'start_date')
  final DateTime startDate;

  Map<String, Object?> toJson() => _$ReturnToSystemToJson(this);
}
