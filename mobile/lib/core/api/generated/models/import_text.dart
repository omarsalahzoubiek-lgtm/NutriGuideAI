// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'import_text.g.dart';

@JsonSerializable()
class ImportText {
  const ImportText({
    required this.text,
  });
  
  factory ImportText.fromJson(Map<String, Object?> json) => _$ImportTextFromJson(json);
  
  final String text;

  Map<String, Object?> toJson() => _$ImportTextToJson(this);
}
