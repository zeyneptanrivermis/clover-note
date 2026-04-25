import 'package:mobile/core/enums/visibility_type.dart';

class CreateRepositoryRequest {
  final String name;
  final String? description;
  final VisibilityType visibility;
  final String? color;

  const CreateRepositoryRequest({
    required this.name,
    this.description,
    required this.visibility,
    this.color,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'visibility': visibility.value,
        'color': color,
      };
}
