import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  static const int qualificationMaxLength = 255;
  static const int institutionMaxLength = 255;

  const Education({
    this.id,
    required this.qualification,
    required this.institution,
    required this.startYear,
    this.endYear,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final int? id;
  final String qualification;
  final String institution;
  final int startYear;
  final int? endYear;
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String starredByNames;

  Map<String, dynamic> toJson() => _$EducationToJson(this);

  bool get isOngoing => endYear == null;

  String get period {
    final end = endYear?.toString() ?? 'Present';
    return '$startYear — $end';
  }
}
