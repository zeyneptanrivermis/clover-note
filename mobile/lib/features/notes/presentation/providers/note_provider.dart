import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api/dio_client.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/note_remote_data_source.dart';
import '../../data/repositories/note_repository_impl.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/note_repository.dart';
import '../../domain/usecases/get_notes_usecase.dart';
import '../../domain/usecases/get_note_by_id_usecase.dart';
import '../../domain/usecases/get_community_notes_usecase.dart';
import '../../domain/usecases/create_note_usecase.dart';
import '../../domain/usecases/update_note_usecase.dart';
import '../../domain/models/create_note_request.dart';
import '../../domain/models/update_note_request.dart';

// ─── Dependency Injection ───

final noteRemoteDataSourceProvider = Provider<NoteRemoteDataSource>((ref) {
  return NoteRemoteDataSourceImpl(dio: DioClient.instance.dio);
});

final noteRepositoryProvider = Provider<INoteRepository>((ref) {
  return NoteRepositoryImpl(
    remoteDataSource: ref.read(noteRemoteDataSourceProvider),
  );
});

final getNotesUseCaseProvider = Provider<GetNotesUseCase>((ref) {
  return GetNotesUseCase(ref.read(noteRepositoryProvider));
});

final getNoteByIdUseCaseProvider = Provider<GetNoteByIdUseCase>((ref) {
  return GetNoteByIdUseCase(ref.read(noteRepositoryProvider));
});

final createNoteUseCaseProvider = Provider<CreateNoteUseCase>((ref) {
  return CreateNoteUseCase(ref.read(noteRepositoryProvider));
});

final updateNoteUseCaseProvider = Provider<UpdateNoteUseCase>((ref) {
  return UpdateNoteUseCase(ref.read(noteRepositoryProvider));
});

final getCommunityNotesUseCaseProvider = Provider<GetCommunityNotesUseCase>((ref) {
  return GetCommunityNotesUseCase(ref.read(noteRepositoryProvider));
});

// Community-specific notes: autoDispose + family — isolated state per communityId
final communityNotesFamilyProvider =
    FutureProvider.autoDispose.family<List<NoteEntity>, String>((ref, communityId) async {
  final useCase = ref.read(getCommunityNotesUseCaseProvider);
  final result = await useCase(communityId);
  return result.fold(
    (f) => throw Exception(f.message),
    (notes) => notes,
  );
});

// ─── State Management ───

final noteProvider = StateNotifierProvider<NoteNotifier, NoteState>((ref) {
  return NoteNotifier(
    getNotesUseCase: ref.read(getNotesUseCaseProvider),
    getNoteByIdUseCase: ref.read(getNoteByIdUseCaseProvider),
    createNoteUseCase: ref.read(createNoteUseCaseProvider),
    updateNoteUseCase: ref.read(updateNoteUseCaseProvider),
  );
});

class NoteState {
  final bool isLoading;
  final String? errorMessage;
  final List<NoteEntity> notes;
  final NoteEntity? selectedNote;

  NoteState({
    this.isLoading = false,
    this.errorMessage,
    this.notes = const [],
    this.selectedNote,
  });

  NoteState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<NoteEntity>? notes,
    NoteEntity? selectedNote,
  }) {
    return NoteState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      notes: notes ?? this.notes,
      selectedNote: selectedNote ?? this.selectedNote,
    );
  }
}

class NoteNotifier extends StateNotifier<NoteState> {
  final GetNotesUseCase _getNotesUseCase;
  final GetNoteByIdUseCase _getNoteByIdUseCase;
  final CreateNoteUseCase _createNoteUseCase;
  final UpdateNoteUseCase _updateNoteUseCase;

  NoteNotifier({
    required GetNotesUseCase getNotesUseCase,
    required GetNoteByIdUseCase getNoteByIdUseCase,
    required CreateNoteUseCase createNoteUseCase,
    required UpdateNoteUseCase updateNoteUseCase,
  })  : _getNotesUseCase = getNotesUseCase,
        _getNoteByIdUseCase = getNoteByIdUseCase,
        _createNoteUseCase = createNoteUseCase,
        _updateNoteUseCase = updateNoteUseCase,
        super(NoteState());

  Future<void> fetchNotes({String? repositoryId}) async {
    state = state.copyWith(isLoading: true);
    final result = await _getNotesUseCase(repositoryId);
    
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (notes) => state = state.copyWith(isLoading: false, notes: notes),
    );
  }

  Future<void> fetchNoteById(String id) async {
    state = state.copyWith(isLoading: true);
    final result = await _getNoteByIdUseCase(id);
    
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (note) => state = state.copyWith(isLoading: false, selectedNote: note),
    );
  }

  Future<String?> createNote(CreateNoteRequest request) async {
    state = state.copyWith(isLoading: true);
    final result = await _createNoteUseCase(request);

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
        return null;
      },
      (noteId) {
        state = state.copyWith(isLoading: false);
        fetchNotes(repositoryId: request.repositoryId);
        return noteId;
      },
    );
  }

  Future<bool> updateNote(String id, UpdateNoteRequest request) async {
    state = state.copyWith(isLoading: true);
    final result = await _updateNoteUseCase(UpdateNoteParams(id: id, request: request));
    
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
        return false;
      },
      (success) {
        state = state.copyWith(isLoading: false);
        if (success) fetchNoteById(id);
        return success;
      },
    );
  }

  void clearError() => state = state.copyWith(errorMessage: null);

  void clearNotes() => state = state.copyWith(notes: []);
}
