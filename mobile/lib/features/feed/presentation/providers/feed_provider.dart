import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/feed/data/repositories/feed_repository.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';

enum FeedType { forYou, following, trending }

class FeedState {
  final FeedType type;
  final List<NoteListItem> notes;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final int currentPage;

  const FeedState({
    required this.type,
    required this.notes,
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    this.error,
    required this.currentPage,
  });

  FeedState copyWith({
    FeedType? type,
    List<NoteListItem>? notes,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
    int? currentPage,
  }) =>
      FeedState(
        type: type ?? this.type,
        notes: notes ?? this.notes,
        isLoading: isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        hasMore: hasMore ?? this.hasMore,
        error: error,
        currentPage: currentPage ?? this.currentPage,
      );

  static FeedState initial() => const FeedState(
        type: FeedType.forYou,
        notes: [],
        isLoading: true,
        isLoadingMore: false,
        hasMore: false,
        currentPage: 1,
      );
}

class FeedNotifier extends StateNotifier<FeedState> {
  final FeedRepository _repository;

  FeedNotifier(this._repository) : super(FeedState.initial()) {
    loadFeed(FeedType.forYou);
  }

  Future<void> loadFeed(FeedType type) async {
    state = state.copyWith(
      type: type,
      notes: [],
      isLoading: true,
      error: null,
      hasMore: false,
      currentPage: 1,
    );

    final notes = await _fetchForType(type, page: 1);
    state = state.copyWith(
      notes: notes,
      isLoading: false,
      hasMore: type == FeedType.following && notes.length >= 20,
      currentPage: 1,
    );
  }

  Future<void> refresh() => loadFeed(state.type);

  Future<void> loadMore() async {
    if (state.type != FeedType.following) return;
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);
    final nextPage = state.currentPage + 1;
    final more = await _repository.getFollowingFeed(page: nextPage);
    state = state.copyWith(
      notes: [...state.notes, ...more],
      isLoadingMore: false,
      hasMore: more.length >= 20,
      currentPage: nextPage,
    );
  }

  Future<List<NoteListItem>> _fetchForType(FeedType type, {int page = 1}) {
    switch (type) {
      case FeedType.following:
        return _repository.getFollowingFeed(page: page);
      case FeedType.trending:
        return _repository.getTrendingFeed();
      case FeedType.forYou:
        return _repository.getForYouFeed();
    }
  }
}

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>(
  (ref) => FeedNotifier(FeedRepository()),
);
