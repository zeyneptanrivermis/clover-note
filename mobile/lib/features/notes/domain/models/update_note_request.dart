import 'dart:io';
import 'package:mobile/core/enums/visibility_type.dart';

class UpdateNoteRequest {
  final String? title;
  final File? file;
  final List<String>? tagIds;
  final VisibilityType? visibility;

  UpdateNoteRequest({
    this.title,
    this.file,
    this.tagIds,
    this.visibility,
  });

  Map<String, dynamic> toJson() {
    return {
      if (title != null) 'Title': title,
      if (tagIds != null) 'TagIds': tagIds,
      if (visibility != null) 'Visibility': visibility!.value,
    };
  }
}
