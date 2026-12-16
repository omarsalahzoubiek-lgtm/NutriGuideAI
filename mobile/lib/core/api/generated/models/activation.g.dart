// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Activation _$ActivationFromJson(Map<String, dynamic> json) => Activation(
  durationDays: (json['duration_days'] as num).toInt(),
  startDate: DateTime.parse(json['start_date'] as String),
  acknowledgeWarnings: json['acknowledge_warnings'] as bool? ?? false,
  repeat: json['repeat'] as bool? ?? false,
);

Map<String, dynamic> _$ActivationToJson(Activation instance) =>
    <String, dynamic>{
      'acknowledge_warnings': instance.acknowledgeWarnings,
      'duration_days': instance.durationDays,
      'repeat': instance.repeat,
      'start_date': instance.startDate.toIso8601String(),
    };
