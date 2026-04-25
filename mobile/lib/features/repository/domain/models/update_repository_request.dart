import 'package:mobile/core/enums/visibility_type.dart';

class UpdateRepositoryRequest {
  final String? name;
  final String? description;
  final VisibilityType? visibility;
  final String? color;

  const UpdateRepositoryRequest({
    this.name,
    this.description,
    this.visibility,
    this.color,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (name != null) map['name'] = name;
    if (description != null) map['description'] = description;
    if (visibility != null) map['visibility'] = visibility!.value;
    if (color != null) map['color'] = color;
    return map;
  }
}
