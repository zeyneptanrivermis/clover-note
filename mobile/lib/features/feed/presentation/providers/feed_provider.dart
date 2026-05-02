import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/feed/data/repositories/feed_repository.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';
import 'package:mobile/features/posts/domain/entities/post_entity.dart';
import '../../data/models/feed_response.dart';

enum FeedType { forYou, following, trending, community }

class FeedState {
  final FeedType type;
  final List<dynamic> items; // Can be NoteListItem or PostEntity
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final String? nextCursor;
  final int currentPage;

  const FeedState({
    required this.type,
    required this.items,
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    this.error,
    this.nextCursor,
    required this.currentPage,
  });

  FeedState copyWith({
    FeedType? type,
    List<dynamic>? items,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
    String? nextCursor,
    int? currentPage,
  }) =>
      FeedState(
        type: type ?? this.type,
        items: items ?? this.items,
        isLoading: isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        hasMore: hasMore ?? this.hasMore,
        error: error,
        nextCursor: nextCursor ?? this.nextCursor,
        currentPage: currentPage ?? this.currentPage,
      );

  static FeedState initial() => const FeedState(
        type: FeedType.forYou,
        items: [],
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
    state = state.copyWith(type: type, isLoading: true, items: [], currentPage: 1, nextCursor: null);

    final response = await _fetchForType(type);
    
    final merged = _mergeAndSort(response.notes, response.posts);

    state = state.copyWith(
      items: merged,
      isLoading: false,
      hasMore: (type == FeedType.following) 
          ? response.nextCursor != null 
          : (response.notes.length >= 20 || response.posts.length >= 20),
      nextCursor: response.nextCursor,
    );
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);
    final nextPage = state.currentPage + 1;

    final response = await _fetchForType(state.type, page: nextPage, cursor: state.nextCursor);
    
    final newMerged = _mergeAndSort(response.notes, response.posts);
    
    state = state.copyWith(
      items: [...state.items, ...newMerged],
      isLoadingMore: false,
      currentPage: nextPage,
      hasMore: (state.type == FeedType.following) 
          ? response.nextCursor != null 
          : (response.notes.isNotEmpty || response.posts.isNotEmpty),
      nextCursor: response.nextCursor,
    );
  }

  Future<void> refresh() async {
    await loadFeed(state.type);
  }

  Future<FeedResponse> _fetchForType(FeedType type, {int page = 1, String? cursor}) async {
    switch (type) {
      case FeedType.following:
        return await _repository.getFollowingFeed(cursor: cursor);
      case FeedType.trending:
        return await _repository.getTrendingFeed(page: page);
      case FeedType.community:
        return await _repository.getCommunityFeed(page: page);
      case FeedType.forYou:
      default:
        return await _repository.getForYouFeed(page: page);
    }
  }

  List<dynamic> _mergeAndSort(List<NoteListItem> notes, List<PostEntity> posts) {
    final List<dynamic> merged = [...notes, ...posts];
    merged.sort((a, b) {
      final dateA = (a is NoteListItem) ? a.createdAt : (a as PostEntity).createdAt;
      final dateB = (b is NoteListItem) ? b.createdAt : (b as PostEntity).createdAt;
      return dateB.compareTo(dateA);
    });
    return merged;
  }
}

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>((ref) {
  return FeedNotifier(FeedRepository());
});
