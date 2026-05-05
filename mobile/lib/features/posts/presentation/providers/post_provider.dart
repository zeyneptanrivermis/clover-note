import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import '../../data/datasources/post_remote_data_source.dart';
import '../../data/repositories/post_repository_impl.dart';
import '../../domain/entities/post_entity.dart';
import '../../domain/models/create_post_request.dart';
import '../../domain/repositories/i_post_repository.dart';
import '../../domain/usecases/create_post_usecase.dart';
import '../../domain/usecases/delete_post_usecase.dart';
import '../../domain/usecases/delete_post_comment_usecase.dart';
import '../../domain/usecases/get_community_posts_usecase.dart';
import '../../domain/usecases/get_post_by_id_usecase.dart';
import '../../domain/usecases/get_post_comments_usecase.dart';
import '../../domain/usecases/get_user_posts_usecase.dart';
import '../../domain/usecases/add_post_comment_usecase.dart';
import '../../domain/usecases/pin_post_usecase.dart';
import '../../domain/usecases/toggle_post_like_usecase.dart';
import '../../domain/usecases/update_post_usecase.dart';
import '../../domain/usecases/vote_poll_usecase.dart';
import '../../domain/usecases/record_post_view_usecase.dart';

// ─── Dependency Injection ───────────────────────────────────────────────────

final postRemoteDataSourceProvider = Provider<PostRemoteDataSource>((ref) {
  return PostRemoteDataSourceImpl(dio: DioClient.instance.dio);
});

final postRepositoryProvider = Provider<IPostRepository>((ref) {
  return PostRepositoryImpl(
    remoteDataSource: ref.read(postRemoteDataSourceProvider),
  );
});

final createPostUseCaseProvider = Provider<CreatePostUseCase>((ref) =>
    CreatePostUseCase(ref.read(postRepositoryProvider)));

final getPostByIdUseCaseProvider = Provider<GetPostByIdUseCase>((ref) =>
    GetPostByIdUseCase(ref.read(postRepositoryProvider)));

final updatePostUseCaseProvider = Provider<UpdatePostUseCase>((ref) =>
    UpdatePostUseCase(ref.read(postRepositoryProvider)));

final deletePostUseCaseProvider = Provider<DeletePostUseCase>((ref) =>
    DeletePostUseCase(ref.read(postRepositoryProvider)));

final getCommunityPostsUseCaseProvider = Provider<GetCommunityPostsUseCase>((ref) =>
    GetCommunityPostsUseCase(ref.read(postRepositoryProvider)));

final getUserPostsUseCaseProvider = Provider<GetUserPostsUseCase>((ref) =>
    GetUserPostsUseCase(ref.read(postRepositoryProvider)));

final togglePostLikeUseCaseProvider = Provider<TogglePostLikeUseCase>((ref) =>
    TogglePostLikeUseCase(ref.read(postRepositoryProvider)));

final pinPostUseCaseProvider = Provider<PinPostUseCase>((ref) =>
    PinPostUseCase(ref.read(postRepositoryProvider)));

final unpinPostUseCaseProvider = Provider<UnpinPostUseCase>((ref) =>
    UnpinPostUseCase(ref.read(postRepositoryProvider)));

final getPostCommentsUseCaseProvider = Provider<GetPostCommentsUseCase>((ref) =>
    GetPostCommentsUseCase(ref.read(postRepositoryProvider)));

final addPostCommentUseCaseProvider = Provider<AddPostCommentUseCase>((ref) =>
    AddPostCommentUseCase(ref.read(postRepositoryProvider)));

final deletePostCommentUseCaseProvider = Provider<DeletePostCommentUseCase>((ref) =>
    DeletePostCommentUseCase(ref.read(postRepositoryProvider)));

final toggleCommentLikeUseCaseProvider = Provider<ToggleCommentLikeUseCase>((ref) =>
    ToggleCommentLikeUseCase(ref.read(postRepositoryProvider)));

final voteOnPollUseCaseProvider = Provider<VoteOnPollUseCase>((ref) =>
    VoteOnPollUseCase(ref.read(postRepositoryProvider)));

final closePollUseCaseProvider = Provider<ClosePollUseCase>((ref) =>
    ClosePollUseCase(ref.read(postRepositoryProvider)));

final recordPostViewUseCaseProvider = Provider<RecordPostViewUseCase>((ref) =>
    RecordPostViewUseCase(ref.read(postRepositoryProvider)));

// Community-specific posts: autoDispose + family so each community has isolated state
// that doesn't pollute the global feed postProvider.
final communityPostsFamilyProvider =
    FutureProvider.autoDispose.family<List<PostEntity>, String>((ref, communityId) async {
  final useCase = ref.read(getCommunityPostsUseCaseProvider);
  final result = await useCase(GetPagedPostsParams(id: communityId, pageNumber: 1));
  return result.fold(
    (f) => throw Exception(f.message),
    (posts) => posts,
  );
});

// ─── State ──────────────────────────────────────────────────────────────────

class PostState {
  final bool isLoading;
  final bool isActionLoading;
  final String? errorMessage;
  final List<PostEntity> posts;
  final PostEntity? selectedPost;
  final List<PostCommentEntity> comments;

  PostState({
    this.isLoading = false,
    this.isActionLoading = false,
    this.errorMessage,
    this.posts = const [],
    this.selectedPost,
    this.comments = const [],
  });

  PostState copyWith({
    bool? isLoading,
    bool? isActionLoading,
    String? errorMessage,
    List<PostEntity>? posts,
    PostEntity? selectedPost,
    List<PostCommentEntity>? comments,
  }) {
    return PostState(
      isLoading: isLoading ?? this.isLoading,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      errorMessage: errorMessage,
      posts: posts ?? this.posts,
      selectedPost: selectedPost ?? this.selectedPost,
      comments: comments ?? this.comments,
    );
  }
}

// ─── Notifier ───────────────────────────────────────────────────────────────

final postProvider = StateNotifierProvider<PostNotifier, PostState>((ref) {
  return PostNotifier(
    createPostUseCase: ref.read(createPostUseCaseProvider),
    getPostByIdUseCase: ref.read(getPostByIdUseCaseProvider),
    updatePostUseCase: ref.read(updatePostUseCaseProvider),
    deletePostUseCase: ref.read(deletePostUseCaseProvider),
    getCommunityPostsUseCase: ref.read(getCommunityPostsUseCaseProvider),
    getUserPostsUseCase: ref.read(getUserPostsUseCaseProvider),
    togglePostLikeUseCase: ref.read(togglePostLikeUseCaseProvider),
    pinPostUseCase: ref.read(pinPostUseCaseProvider),
    unpinPostUseCase: ref.read(unpinPostUseCaseProvider),
    getPostCommentsUseCase: ref.read(getPostCommentsUseCaseProvider),
    addPostCommentUseCase: ref.read(addPostCommentUseCaseProvider),
    deletePostCommentUseCase: ref.read(deletePostCommentUseCaseProvider),
    toggleCommentLikeUseCase: ref.read(toggleCommentLikeUseCaseProvider),
    voteOnPollUseCase: ref.read(voteOnPollUseCaseProvider),
    closePollUseCase: ref.read(closePollUseCaseProvider),
    recordPostViewUseCase: ref.read(recordPostViewUseCaseProvider),
  );
});

class PostNotifier extends StateNotifier<PostState> {
  final CreatePostUseCase _createPostUseCase;
  final GetPostByIdUseCase _getPostByIdUseCase;
  final UpdatePostUseCase _updatePostUseCase;
  final DeletePostUseCase _deletePostUseCase;
  final GetCommunityPostsUseCase _getCommunityPostsUseCase;
  final GetUserPostsUseCase _getUserPostsUseCase;
  final TogglePostLikeUseCase _togglePostLikeUseCase;
  final PinPostUseCase _pinPostUseCase;
  final UnpinPostUseCase _unpinPostUseCase;
  final GetPostCommentsUseCase _getPostCommentsUseCase;
  final AddPostCommentUseCase _addPostCommentUseCase;
  final DeletePostCommentUseCase _deletePostCommentUseCase;
  final ToggleCommentLikeUseCase _toggleCommentLikeUseCase;
  final VoteOnPollUseCase _voteOnPollUseCase;
  final ClosePollUseCase _closePollUseCase;
  final RecordPostViewUseCase _recordPostViewUseCase;

  PostNotifier({
    required CreatePostUseCase createPostUseCase,
    required GetPostByIdUseCase getPostByIdUseCase,
    required UpdatePostUseCase updatePostUseCase,
    required DeletePostUseCase deletePostUseCase,
    required GetCommunityPostsUseCase getCommunityPostsUseCase,
    required GetUserPostsUseCase getUserPostsUseCase,
    required TogglePostLikeUseCase togglePostLikeUseCase,
    required PinPostUseCase pinPostUseCase,
    required UnpinPostUseCase unpinPostUseCase,
    required GetPostCommentsUseCase getPostCommentsUseCase,
    required AddPostCommentUseCase addPostCommentUseCase,
    required DeletePostCommentUseCase deletePostCommentUseCase,
    required ToggleCommentLikeUseCase toggleCommentLikeUseCase,
    required VoteOnPollUseCase voteOnPollUseCase,
    required ClosePollUseCase closePollUseCase,
    required RecordPostViewUseCase recordPostViewUseCase,
  })  : _createPostUseCase = createPostUseCase,
        _getPostByIdUseCase = getPostByIdUseCase,
        _updatePostUseCase = updatePostUseCase,
        _deletePostUseCase = deletePostUseCase,
        _getCommunityPostsUseCase = getCommunityPostsUseCase,
        _getUserPostsUseCase = getUserPostsUseCase,
        _togglePostLikeUseCase = togglePostLikeUseCase,
        _pinPostUseCase = pinPostUseCase,
        _unpinPostUseCase = unpinPostUseCase,
        _getPostCommentsUseCase = getPostCommentsUseCase,
        _addPostCommentUseCase = addPostCommentUseCase,
        _deletePostCommentUseCase = deletePostCommentUseCase,
        _toggleCommentLikeUseCase = toggleCommentLikeUseCase,
        _voteOnPollUseCase = voteOnPollUseCase,
        _closePollUseCase = closePollUseCase,
        _recordPostViewUseCase = recordPostViewUseCase,
        super(PostState());

  Future<void> fetchCommunityPosts(String communityId, {int page = 1}) async {
    state = state.copyWith(isLoading: true);
    final result = await _getCommunityPostsUseCase(
        GetPagedPostsParams(id: communityId, pageNumber: page));
    result.fold(
      (f) => state = state.copyWith(isLoading: false, errorMessage: f.message),
      (posts) => state = state.copyWith(isLoading: false, posts: posts),
    );
  }

  Future<void> fetchUserPosts(String userId, {int page = 1}) async {
    state = state.copyWith(isLoading: true);
    final result = await _getUserPostsUseCase(
        GetPagedPostsParams(id: userId, pageNumber: page));
    result.fold(
      (f) => state = state.copyWith(isLoading: false, errorMessage: f.message),
      (posts) => state = state.copyWith(isLoading: false, posts: posts),
    );
  }

  Future<void> fetchPostById(String id) async {
    state = state.copyWith(isLoading: true);
    final result = await _getPostByIdUseCase(id);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, errorMessage: f.message),
      (post) => state = state.copyWith(isLoading: false, selectedPost: post),
    );
  }

  Future<PostEntity?> createPost(CreatePostRequest request) async {
    state = state.copyWith(isActionLoading: true);
    final result = await _createPostUseCase(request);
    return result.fold(
      (f) {
        state = state.copyWith(isActionLoading: false, errorMessage: f.message);
        return null;
      },
      (post) {
        if (post != null) {
          state = state.copyWith(
              isActionLoading: false, posts: [post, ...state.posts]);
        } else {
          state = state.copyWith(isActionLoading: false);
        }
        return post;
      },
    );
  }

  Future<bool> deletePost(String id) async {
    state = state.copyWith(isActionLoading: true);
    final result = await _deletePostUseCase(id);
    return result.fold(
      (f) {
        state = state.copyWith(isActionLoading: false, errorMessage: f.message);
        return false;
      },
      (_) {
        state = state.copyWith(
          isActionLoading: false,
          posts: state.posts.where((p) => p.id != id).toList(),
        );
        return true;
      },
    );
  }

  Future<bool> toggleLike(String id) async {
    final result = await _togglePostLikeUseCase(id);
    result.fold((_) {}, (_) {
      state = state.copyWith(
        posts: state.posts.map((p) {
          if (p.id != id) return p;
          final liked = !p.isLikedByMe;
          return PostEntity(
            id: p.id, title: p.title, content: p.content, imageUrl: p.imageUrl,
            postType: p.postType, isPinned: p.isPinned, createdAt: p.createdAt,
            likeCount: liked ? p.likeCount + 1 : p.likeCount - 1,
            commentCount: p.commentCount, viewCount: p.viewCount,
            isLikedByMe: liked, authorId: p.authorId, authorName: p.authorName,
            authorUsername: p.authorUsername, authorAvatarUrl: p.authorAvatarUrl,
            communityId: p.communityId, communityName: p.communityName,
            linkedNoteId: p.linkedNoteId, linkedNoteTitle: p.linkedNoteTitle,
            poll: p.poll,
          );
        }).toList(),
      );
    });
    return result.isRight();
  }

  Future<void> fetchComments(String postId) async {
    state = state.copyWith(isLoading: true);
    final result = await _getPostCommentsUseCase(postId);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, errorMessage: f.message),
      (comments) => state = state.copyWith(isLoading: false, comments: comments),
    );
  }

  Future<PostCommentEntity?> addComment(AddCommentParams params) async {
    state = state.copyWith(isActionLoading: true);
    final result = await _addPostCommentUseCase(params);
    return result.fold(
      (f) {
        state = state.copyWith(isActionLoading: false, errorMessage: f.message);
        return null;
      },
      (comment) {
        state = state.copyWith(isActionLoading: false);
        if (comment != null) fetchComments(params.postId);
        return comment;
      },
    );
  }

  Future<bool> voteOnPoll(VotePollParams params) async {
    state = state.copyWith(isActionLoading: true);
    final result = await _voteOnPollUseCase(params);
    return result.fold(
      (f) {
        state = state.copyWith(isActionLoading: false, errorMessage: f.message);
        return false;
      },
      (_) {
        state = state.copyWith(isActionLoading: false);
        fetchPostById(params.postId);
        return true;
      },
    );
  }

  Future<bool> pinPost(String id, {bool unpin = false}) async {
    final result = unpin
        ? await _unpinPostUseCase(id)
        : await _pinPostUseCase(id);
    result.fold((_) {}, (_) => fetchCommunityPosts(
        state.posts.firstWhere((p) => p.id == id, orElse: () => state.posts.first).communityId ?? ''));
    return result.isRight();
  }

  Future<void> recordView(String postId) async {
    await _recordPostViewUseCase(postId);
  }

  void clearError() => state = state.copyWith(errorMessage: null);
}
