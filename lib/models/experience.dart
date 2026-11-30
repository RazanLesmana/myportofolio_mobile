import 'package:json_annotation/json_annotation.dart';
part 'experience.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    this.id,
    required this.title,
    this.company = '',
    this.companyLogo = '',
    this.companyOrder = 0,
    this.description = '',
    this.category = 'volunteer',
    this.categoryDisplay = '',
    this.period = '',
    this.endedAt = '',
    this.isOngoing = true,
    this.isFeatured = false,
    this.order = 0,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String company;
  final String companyLogo;
  final int companyOrder;
  final String description;
  final String category;
  @JsonKey(includeToJson: false)
  final String categoryDisplay;
  final String period;
  final String endedAt;
  @JsonKey(includeToJson: false)
  final bool isOngoing;
  final bool isFeatured;
  final int order;
  @JsonKey(includeToJson: false)
  final int starCount;
  @JsonKey(includeToJson: false)
  final bool isStarred;
  @JsonKey(includeToJson: false)
  final String starredByNames;

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);
  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
