import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/community/data/models/community_model.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';
import '../../data/repositories/search_repository_impl.dart';
import '../../domain/entities/search_result_entity.dart';
import '../../domain/repositories/i_search_repository.dart';
import '../../domain/usecases/global_search_usecase.dart';
import '../../domain/usecases/search_communities_usecase.dart';
import '../../domain/usecases/search_notes_usecase.dart';

// ─── Dependency Injection ───────────────────────────────────────────────────

final searchRepositoryProvider = Provider<ISearchRepository>((ref) {
  return SearchRepositoryImpl();
});

final globalSearchUseCaseProvider = Provider<GlobalSearchUseCase>((ref) =>
    GlobalSearchUseCase(ref.read(searchRepositoryProvider)));

final searchNotesUseCaseProvider = Provider<SearchNotesUseCase>((ref) =>
    SearchNotesUseCase(ref.read(searchRepositoryProvider)));

final searchCommunitiesUseCaseProvider = Provider<SearchCommunitiesUseCase>((ref) =>
    SearchCommunitiesUseCase(ref.read(searchRepositoryProvider)));

// ─── State ──────────────────────────────────────────────────────────────────

class SearchState {
  final bool isLoading;
  final String? errorMessage;
  final String query;
  final GlobalSearchResultEntity? globalResult;
  final List<NoteListItem> noteResults;
  final List<CommunityModel> communityResults;

  SearchState({
    this.isLoading = false,
    this.errorMessage,
    this.query = '',
    this.globalResult,
    this.noteResults = const [],
    this.communityResults = const [],
  });

  bool get hasResults =>
      globalResult != null ||
      noteResults.isNotEmpty ||
      communityResults.isNotEmpty;

  SearchState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? query,
    GlobalSearchResultEntity? globalResult,
    List<NoteListItem>? noteResults,
    List<CommunityModel>? communityResults,
  }) {
    return SearchState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      query: query ?? this.query,
      globalResult: globalResult ?? this.globalResult,
      noteResults: noteResults ?? this.noteResults,
      communityResults: communityResults ?? this.communityResults,
    );
  }

  SearchState cleared() => SearchState();
}

// ─── Notifier ───────────────────────────────────────────────────────────────

final searchProvider = StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  return SearchNotifier(
    globalSearchUseCase: ref.read(globalSearchUseCaseProvider),
    searchNotesUseCase: ref.read(searchNotesUseCaseProvider),
    searchCommunitiesUseCase: ref.read(searchCommunitiesUseCaseProvider),
  );
});

class SearchNotifier extends StateNotifier<SearchState> {
  final GlobalSearchUseCase _globalSearchUseCase;
  final SearchNotesUseCase _searchNotesUseCase;
  final SearchCommunitiesUseCase _searchCommunitiesUseCase;

  SearchNotifier({
    required GlobalSearchUseCase globalSearchUseCase,
    required SearchNotesUseCase searchNotesUseCase,
    required SearchCommunitiesUseCase searchCommunitiesUseCase,
  })  : _globalSearchUseCase = globalSearchUseCase,
        _searchNotesUseCase = searchNotesUseCase,
        _searchCommunitiesUseCase = searchCommunitiesUseCase,
        super(SearchState());

  Future<void> globalSearch(String query) async {
    if (query.trim().isEmpty) {
      state = state.cleared();
      return;
    }
    state = state.copyWith(isLoading: true, query: query);
    final result = await _globalSearchUseCase(query);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, errorMessage: f.message),
      (r) => state = state.copyWith(isLoading: false, globalResult: r),
    );
  }

  Future<void> searchNotes(String query, {int page = 1}) async {
    state = state.copyWith(isLoading: true, query: query);
    final result = await _searchNotesUseCase(
        SearchQueryParams(query: query, pageNumber: page));
    result.fold(
      (f) => state = state.copyWith(isLoading: false, errorMessage: f.message),
      (notes) => state = state.copyWith(isLoading: false, noteResults: notes),
    );
  }

  Future<void> searchCommunities(String query, {int page = 1}) async {
    state = state.copyWith(isLoading: true, query: query);
    final result = await _searchCommunitiesUseCase(
        SearchQueryParams(query: query, pageNumber: page));
    result.fold(
      (f) => state = state.copyWith(isLoading: false, errorMessage: f.message),
      (communities) =>
          state = state.copyWith(isLoading: false, communityResults: communities),
    );
  }

  void clear() => state = state.cleared();
  void clearError() => state = state.copyWith(errorMessage: null);
}
