import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/collection_model.dart';
import '../../data/models/note_list_item.dart';
import '../../data/repositories/collection_repository_impl.dart';
import '../../domain/repositories/i_collection_repository.dart';

final collectionRepositoryProvider = Provider<ICollectionRepository>((ref) {
  return CollectionRepositoryImpl();
});

class CollectionState {
  final bool isLoading;
  final List<CollectionModel> collections;
  final Map<String, List<NoteListItem>> collectionNotes;
  final String? errorMessage;

  CollectionState({
    this.isLoading = false,
    this.collections = const [],
    this.collectionNotes = const {},
    this.errorMessage,
  });

  CollectionState copyWith({
    bool? isLoading,
    List<CollectionModel>? collections,
    Map<String, List<NoteListItem>>? collectionNotes,
    String? errorMessage,
  }) {
    return CollectionState(
      isLoading: isLoading ?? this.isLoading,
      collections: collections ?? this.collections,
      collectionNotes: collectionNotes ?? this.collectionNotes,
      errorMessage: errorMessage,
    );
  }
}

class CollectionNotifier extends StateNotifier<CollectionState> {
  final ICollectionRepository _repository;

  CollectionNotifier(this._repository) : super(CollectionState());

  Future<void> fetchMyCollections() async {
    state = state.copyWith(isLoading: true);
    final result = await _repository.getMyCollections();
    result.fold(
      (f) => state = state.copyWith(isLoading: false, errorMessage: f.message),
      (collections) => state = state.copyWith(isLoading: false, collections: collections),
    );
  }

  Future<void> fetchCollectionNotes(String collectionId) async {
    final result = await _repository.getCollectionNotes(collectionId);
    result.fold(
      (f) => state = state.copyWith(errorMessage: f.message),
      (notes) => state = state.copyWith(
        collectionNotes: {...state.collectionNotes, collectionId: notes},
      ),
    );
  }

  Future<bool> createCollection(String name, {bool isPublic = false}) async {
    final result = await _repository.createCollection(name, isPublic: isPublic);
    return result.fold(
      (f) {
        state = state.copyWith(errorMessage: f.message);
        return false;
      },
      (id) {
        fetchMyCollections();
        return true;
      },
    );
  }

  Future<bool> addNoteToCollection(String collectionId, String noteId) async {
    final result = await _repository.addNoteToCollection(collectionId, noteId);
    return result.fold(
      (f) {
        state = state.copyWith(errorMessage: f.message);
        return false;
      },
      (success) {
        if (success) {
          fetchMyCollections();
          fetchCollectionNotes(collectionId);
        }
        return success;
      },
    );
  }
}

final collectionProvider = StateNotifierProvider<CollectionNotifier, CollectionState>((ref) {
  return CollectionNotifier(ref.read(collectionRepositoryProvider));
});
