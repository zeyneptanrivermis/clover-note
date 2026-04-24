import 'package:mobile/core/enums/visibility_type.dart';
import '../../domain/entities/repository_entity.dart';

class RepositoryModel extends RepositoryEntity {
  const RepositoryModel({
    required super.id,
    required super.name,
    super.description,
    required super.visibility,
    required super.ownerId,
    super.ownerName,
    super.noteCount,
    super.memberCount,
    required super.createdAt,
    super.color,
  });

  factory RepositoryModel.fromJson(Map<String, dynamic> json) {
    return RepositoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      visibility: VisibilityType.fromInt(json['visibility'] as int? ?? 2), // Default to private
      ownerId: json['ownerId'] as String? ?? '',
      ownerName: json['ownerName'] as String?,
      noteCount: json['noteCount'] as int? ?? 0,
      memberCount: json['memberCount'] as int? ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      color: json['color'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'visibility': visibility.value,
        'ownerId': ownerId,
        'ownerName': ownerName,
        'noteCount': noteCount,
        'memberCount': memberCount,
        'createdAt': createdAt.toIso8601String(),
        'color': color,
      };

  RepositoryEntity toEntity() => RepositoryEntity(
        id: id,
        name: name,
        description: description,
        visibility: visibility,
        ownerId: ownerId,
        ownerName: ownerName,
        noteCount: noteCount,
        memberCount: memberCount,
        createdAt: createdAt,
        color: color,
      );
}
