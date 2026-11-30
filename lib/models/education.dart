import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    this.id,
    required this.institution,
    required this.degree,
    required this.fieldOfStudy,
    required this.startDate,
    required this.endDate,
    this.description = '',
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final int? id;

  final String institution;
  final String degree;
  final String fieldOfStudy;
  final String startDate;
  final String endDate;

  @JsonKey(defaultValue: '')
  final String description;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
