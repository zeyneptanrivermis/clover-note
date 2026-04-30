import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/models/note_list_item.dart';
import '../../data/repositories/note_bookmark_repository.dart';
import '../../domain/repositories/i_bookmark_repository.dart';
import '../../domain/usecases/bookmark_note_usecase.dart';
import '../../domain/usecases/get_my_bookmarks_usecase.dart';

// ─── Dependency Injection ───────────────────────────────────────────────────

final bookmarkRepositoryProvider = Provider<IBookmarkRepository>((ref) {
  return NoteBookmarkRepository();
});

final bookmarkNoteUseCaseProvider = Provider<BookmarkNoteUseCase>((ref) =>
    BookmarkNoteUseCase(ref.read(bookmarkRepositoryProvider)));

final removeBookmarkUseCaseProvider = Provider<RemoveBookmarkUseCase>((ref) =>
    RemoveBookmarkUseCase(ref.read(bookmarkRepositoryProvider)));

final getMyBookmarksUseCaseProvider = Provider<GetMyBookmarksUseCase>((ref) =>
    GetMyBookmarksUseCase(ref.read(bookmarkRepositoryProvider)));

final getBookmarkStatusUseCaseProvider = Provider<GetBookmarkStatusUseCase>((ref) =>
    GetBookmarkStatusUseCase(ref.read(bookmarkRepositoryProvider)));

// ─── State ──────────────────────────────────────────────────────────────────

class BookmarkState {
  final bool isLoading;
  final String? errorMessage;
  final List<NoteListItem> bookmarks;
  final Map<String, bool> bookmarkStatus;

  BookmarkState({
    this.isLoading = false,
    this.errorMessage,
    this.bookmarks = const [],
    this.bookmarkStatus = const {},
  });

  BookmarkState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<NoteListItem>? bookmarks,
    Map<String, bool>? bookmarkStatus,
  }) {
    return BookmarkState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      bookmarks: bookmarks ?? this.bookmarks,
      bookmarkStatus: bookmarkStatus ?? this.bookmarkStatus,
    );
  }
}

// ─── Notifier ───────────────────────────────────────────────────────────────

final bookmarkProvider = StateNotifierProvider<BookmarkNotifier, BookmarkState>((ref) {
  return BookmarkNotifier(
    bookmarkNoteUseCase: ref.read(bookmarkNoteUseCaseProvider),
    removeBookmarkUseCase: ref.read(removeBookmarkUseCaseProvider),
    getMyBookmarksUseCase: ref.read(getMyBookmarksUseCaseProvider),
    getBookmarkStatusUseCase: ref.read(getBookmarkStatusUseCaseProvider),
  );
});

class BookmarkNotifier extends StateNotifier<BookmarkState> {
  final BookmarkNoteUseCase _bookmarkNoteUseCase;
  final RemoveBookmarkUseCase _removeBookmarkUseCase;
  final GetMyBookmarksUseCase _getMyBookmarksUseCase;
  final GetBookmarkStatusUseCase _getBookmarkStatusUseCase;

  BookmarkNotifier({
    required BookmarkNoteUseCase bookmarkNoteUseCase,
    required RemoveBookmarkUseCase removeBookmarkUseCase,
    required GetMyBookmarksUseCase getMyBookmarksUseCase,
    required GetBookmarkStatusUseCase getBookmarkStatusUseCase,
  })  : _bookmarkNoteUseCase = bookmarkNoteUseCase,
        _removeBookmarkUseCase = removeBookmarkUseCase,
        _getMyBookmarksUseCase = getMyBookmarksUseCase,
        _getBookmarkStatusUseCase = getBookmarkStatusUseCase,
        super(BookmarkState());

  Future<void> fetchMyBookmarks() async {
    state = state.copyWith(isLoading: true);
    final result = await _getMyBookmarksUseCase(NoParams());
    result.fold(
      (f) => state = state.copyWith(isLoading: false, errorMessage: f.message),
      (bookmarks) => state = state.copyWith(isLoading: false, bookmarks: bookmarks),
    );
  }

  Future<void> checkBookmarkStatus(String noteId) async {
    final result = await _getBookmarkStatusUseCase(noteId);
    result.fold(
      (_) {},
      (status) => state = state.copyWith(
        bookmarkStatus: {...state.bookmarkStatus, noteId: status},
      ),
    );
  }

  Future<bool> toggleBookmark(String noteId) async {
    final current = state.bookmarkStatus[noteId] ?? false;
    final result = current
        ? await _removeBookmarkUseCase(noteId)
        : await _bookmarkNoteUseCase(noteId);

    return result.fold(
      (f) {
        state = state.copyWith(errorMessage: f.message);
        return false;
      },
      (_) {
        final newStatus = !current;
        state = state.copyWith(
          bookmarkStatus: {...state.bookmarkStatus, noteId: newStatus},
          bookmarks: newStatus
              ? state.bookmarks
              : state.bookmarks.where((n) => n.id != noteId).toList(),
        );
        return true;
      },
    );
  }

  void clearError() => state = state.copyWith(errorMessage: null);
}
