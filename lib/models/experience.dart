import 'package:json_annotation/json_annotation.dart';
import 'package:myportofolio_mobile/models/date_only_converter.dart';
import 'package:myportofolio_mobile/utils/date_format.dart';

part 'experience.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
@DateOnlyConverter()
class Experience {
  static const Map<String, String> categories = {
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
  };

  static const String defaultCategory = 'full-time';
  static const int titleMaxLength = 255;
  static const int organizationMaxLength = 255;
  static const int projectMaxLength = 255;
  static const int technologiesMaxLength = 255;
  static const int thumbnailMaxLength = 200;

  const Experience({
    this.id,
    required this.title,
    required this.organization,
    required this.description,
    this.project = '',
    this.technologies = '',
    this.category = Experience.defaultCategory,
    this.thumbnail = '',
    required this.startedAt,
    this.endedAt,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String organization;
  final String description;
  @JsonKey(defaultValue: '')
  final String project;
  @JsonKey(defaultValue: '')
  final String technologies;
  final String category;
  @JsonKey(defaultValue: '')
  final String thumbnail;
  final DateTime startedAt;
  final DateTime? endedAt;
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String starredByNames;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);

  bool get isOngoing => endedAt == null;

  String get categoryLabel => categories[category] ?? category;

  String get period {
    final end = endedAt;
    final endLabel = end == null ? 'Present' : formatMonthYear(end);
    return '${formatMonthYear(startedAt)} — $endLabel';
  }

  List<String> get tags {
    return technologies
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();
  }
}
