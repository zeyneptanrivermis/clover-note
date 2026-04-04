import '../models/create_note_request.dart';

abstract class INoteRepository {
  Future<bool> createNote(CreateNoteRequest request);
}








