import 'package:mobile/core/enums/visibility_type.dart';

class RepositoryEntity {
  final String id;
  final String name;
  final String? description;
  final VisibilityType visibility;
  final String ownerId;
  final String? ownerName;
  final int noteCount;
  final int memberCount;
  final DateTime createdAt;
  final String? color; // Hex string

  const RepositoryEntity({
    required this.id,
    required this.name,
    this.description,
    required this.visibility,
    required this.ownerId,
    this.ownerName,
    this.noteCount = 0,
    this.memberCount = 0,
    required this.createdAt,
    this.color,
  });

  bool get isPrivate => visibility == VisibilityType.private;
}
