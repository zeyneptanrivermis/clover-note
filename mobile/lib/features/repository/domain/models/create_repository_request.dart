import 'package:mobile/core/enums/visibility_type.dart';

class CreateRepositoryRequest {
  final String name;
  final String? description;
  final VisibilityType visibility;

  const CreateRepositoryRequest({
    required this.name,
    this.description,
    required this.visibility,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'visibility': visibility.value,
      };
}
