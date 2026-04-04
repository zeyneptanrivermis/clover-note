import 'dart:io';

class CreateNoteRequest {
  final String? repositoryId;
  final String title;
  final File file;
  final List<String>? tagIds;
  final int visibility;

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
      'Visibility': visibility,
    };
  }
}








