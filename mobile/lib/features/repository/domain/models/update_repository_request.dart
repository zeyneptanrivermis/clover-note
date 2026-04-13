import 'package:mobile/core/enums/visibility_type.dart';

class UpdateRepositoryRequest {
  final String? name;
  final String? description;
  final VisibilityType? visibility;

  const UpdateRepositoryRequest({
    this.name,
    this.description,
    this.visibility,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (name != null) map['name'] = name;
    if (description != null) map['description'] = description;
    if (visibility != null) map['visibility'] = visibility!.value;
    return map;
  }
}
