import 'package:mobile/core/enums/visibility_type.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../../domain/models/create_note_request.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/models/update_note_request.dart';
import '../providers/note_provider.dart';
import 'package:mobile/core/services/activity_service.dart';

class NoteController {
  final WidgetRef _ref;
  final ActivityService _activityService = ActivityService();

  NoteController(this._ref);

  Future<PlatformFile?> pickNoteFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'png', 'jpg'],
      withData: kIsWeb,
    );

    if (result != null) {
      return result.files.single;
    }
    return null;
  }

  Future<String?> createNote({
    String? repositoryId,
    required String title,
    String? description,
    required PlatformFile file,
    List<String>? tagIds,
    required VisibilityType visibility,
  }) async {
    final request = CreateNoteRequest(
      repositoryId: repositoryId,
      title: title,
      description: description,
      file: file,
      tagIds: tagIds,
      visibility: visibility,
    );

    final noteId = await _ref.read(noteProvider.notifier).createNote(request);

    if (noteId != null) {
      _activityService.addNoteUploadActivity(title);
    }

    return noteId;
  }

  Future<void> fetchNotes({String? repositoryId}) async {
    await _ref.read(noteProvider.notifier).fetchNotes(repositoryId: repositoryId);
  }

  Future<void> fetchNoteById(String id) async {
    await _ref.read(noteProvider.notifier).fetchNoteById(id);
  }

  Future<bool> updateNote(String id, UpdateNoteRequest request) async {
    debugPrint('NoteController.updateNote called with id: $id');
    final result = await _ref.read(noteProvider.notifier).updateNote(id, request);
    debugPrint('NoteController.updateNote result: $result');
    return result;
  }
}
