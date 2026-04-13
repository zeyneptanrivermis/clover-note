import 'dart:io';
import 'package:mobile/core/enums/visibility_type.dart';

class CreateNoteRequest {
  final String? repositoryId;
  final String title;
  final File file;
  final List<String>? tagIds;
  final VisibilityType visibility;

  CreateNoteRequest({
    this.repositoryId,
    required this.title,
    required this.file,
    this.tagIds,
    required this.visibility,
  });

  Map<String, dynamic> toJson() {
    return {
      if (repositoryId != null) 'RepositoryId': repositoryId,
      'Title': title,
      'TagIds': tagIds,
      'Visibility': visibility.value,
    };
  }
}








