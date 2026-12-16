// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'activation.g.dart';

@JsonSerializable()
class Activation {
  const Activation({
    required this.durationDays,
    required this.startDate,
    this.acknowledgeWarnings = false,
    this.repeat = false,
  });
  
  factory Activation.fromJson(Map<String, Object?> json) => _$ActivationFromJson(json);
  
  @JsonKey(name: 'acknowledge_warnings')
  final bool acknowledgeWarnings;
  @JsonKey(name: 'duration_days')
  final int durationDays;
  final bool repeat;
  @JsonKey(name: 'start_date')
  final DateTime startDate;

  Map<String, Object?> toJson() => _$ActivationToJson(this);
}
