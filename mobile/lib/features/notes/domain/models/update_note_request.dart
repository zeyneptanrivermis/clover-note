import 'package:file_picker/file_picker.dart';
import 'package:mobile/core/enums/visibility_type.dart';

class UpdateNoteRequest {
  final String? title;
  final PlatformFile? file;
  final List<String>? tagIds;
  final String? description;
  final VisibilityType? visibility;

  UpdateNoteRequest({
    this.title,
    this.description,
    this.file,
    this.tagIds,
    this.visibility,
  });

  Map<String, dynamic> toJson() {
    return {
      if (title != null) 'Title': title,
      if (description != null) 'Description': description,
      if (tagIds != null) 'TagIds': tagIds,
      if (visibility != null) 'Visibility': visibility!.value,
    };
  }
}
