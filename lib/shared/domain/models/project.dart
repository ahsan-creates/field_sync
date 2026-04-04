import 'package:freezed_annotation/freezed_annotation.dart';

part 'project.freezed.dart';
part 'project.g.dart';

enum ProjectStatus { active, completed, archived }

@freezed
abstract class Project with _$Project {
  const factory Project({
    required String id,
    required String name,
    required String location,
    required DateTime lastSyncTime,
    @Default(ProjectStatus.active) ProjectStatus status,
  }) = _Project;

  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);
}
