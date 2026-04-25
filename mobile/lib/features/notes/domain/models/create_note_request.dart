import 'package:file_picker/file_picker.dart';
import 'package:mobile/core/enums/visibility_type.dart';

class CreateNoteRequest {
  final String? repositoryId;
  final String title;
  final String? description;
  final PlatformFile file;
  final List<String>? tagIds;
  final VisibilityType visibility;

  CreateNoteRequest({
    this.repositoryId,
    required this.title,
    this.description,
    required this.file,
    this.tagIds,
    required this.visibility,
  });

  Map<String, dynamic> toJson() {
    return {
      if (repositoryId != null) 'RepositoryId': repositoryId,
      'Title': title,
      if (description != null && description!.isNotEmpty) 'Description': description,
      'TagIds': tagIds,
      'Visibility': visibility.value,
    };
  }
}








