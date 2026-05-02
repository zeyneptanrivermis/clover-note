import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api/dio_client.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/repository_remote_data_source.dart';
import '../../data/repositories/repository_repository_impl.dart';
import '../../domain/entities/repository_entity.dart';
import '../../domain/entities/member_entity.dart';
import '../../domain/entities/invitation_entity.dart';
import '../../domain/repositories/i_repository_repository.dart';
import '../../domain/models/create_repository_request.dart';
import '../../domain/models/update_repository_request.dart';
import '../../domain/models/create_invitation_request.dart';
import '../../domain/usecases/get_repositories_usecase.dart';
import '../../domain/usecases/get_community_repositories_usecase.dart';
import '../../domain/usecases/get_repository_usecase.dart';
import '../../domain/usecases/create_repository_usecase.dart';
import '../../domain/usecases/update_repository_usecase.dart';
import '../../domain/usecases/delete_repository_usecase.dart';
import '../../domain/usecases/attach_note_usecase.dart';
import '../../domain/usecases/get_members_usecase.dart';
import '../../domain/usecases/update_member_role_usecase.dart';
import '../../domain/usecases/remove_member_usecase.dart';
import '../../domain/usecases/leave_repository_usecase.dart';
import '../../domain/usecases/get_my_invitations_usecase.dart';
import '../../domain/usecases/send_invitation_usecase.dart';
import '../../domain/usecases/accept_invitation_usecase.dart';
import '../../domain/usecases/reject_invitation_usecase.dart';

// ─── Dependency Injection ───

final repositoryRemoteDataSourceProvider =
    Provider<RepositoryRemoteDataSource>((ref) {
  return RepositoryRemoteDataSourceImpl(dio: DioClient.instance.dio);
});

final repositoryRepositoryProvider = Provider<IRepositoryRepository>((ref) {
  return RepositoryRepositoryImpl(
    remoteDataSource: ref.read(repositoryRemoteDataSourceProvider),
  );
});

final getRepositoriesUseCaseProvider = Provider<GetRepositoriesUseCase>((ref) {
  return GetRepositoriesUseCase(ref.read(repositoryRepositoryProvider));
});

final getCommunityRepositoriesUseCaseProvider =
    Provider<GetCommunityRepositoriesUseCase>((ref) {
  return GetCommunityRepositoriesUseCase(ref.read(repositoryRepositoryProvider));
});

final communityRepositoriesFamilyProvider =
    FutureProvider.autoDispose.family<List<RepositoryEntity>, String>((ref, communityId) async {
  final useCase = ref.read(getCommunityRepositoriesUseCaseProvider);
  final result = await useCase(communityId);
  return result.fold(
    (f) => throw Exception(f.message),
    (repos) => repos,
  );
});

final getRepositoryUseCaseProvider = Provider<GetRepositoryUseCase>((ref) {
  return GetRepositoryUseCase(ref.read(repositoryRepositoryProvider));
});

final createRepositoryUseCaseProvider = Provider<CreateRepositoryUseCase>((ref) {
  return CreateRepositoryUseCase(ref.read(repositoryRepositoryProvider));
});

final updateRepositoryUseCaseProvider = Provider<UpdateRepositoryUseCase>((ref) {
  return UpdateRepositoryUseCase(ref.read(repositoryRepositoryProvider));
});

final deleteRepositoryUseCaseProvider = Provider<DeleteRepositoryUseCase>((ref) {
  return DeleteRepositoryUseCase(ref.read(repositoryRepositoryProvider));
});

final attachNoteUseCaseProvider = Provider<AttachNoteUseCase>((ref) {
  return AttachNoteUseCase(ref.read(repositoryRepositoryProvider));
});

final getMembersUseCaseProvider = Provider<GetMembersUseCase>((ref) {
  return GetMembersUseCase(ref.read(repositoryRepositoryProvider));
});

final updateMemberRoleUseCaseProvider = Provider<UpdateMemberRoleUseCase>((ref) {
  return UpdateMemberRoleUseCase(ref.read(repositoryRepositoryProvider));
});

final removeMemberUseCaseProvider = Provider<RemoveMemberUseCase>((ref) {
  return RemoveMemberUseCase(ref.read(repositoryRepositoryProvider));
});

final leaveRepositoryUseCaseProvider = Provider<LeaveRepositoryUseCase>((ref) {
  return LeaveRepositoryUseCase(ref.read(repositoryRepositoryProvider));
});

final getMyInvitationsUseCaseProvider = Provider<GetMyInvitationsUseCase>((ref) {
  return GetMyInvitationsUseCase(ref.read(repositoryRepositoryProvider));
});

final sendInvitationUseCaseProvider = Provider<SendInvitationUseCase>((ref) {
  return SendInvitationUseCase(ref.read(repositoryRepositoryProvider));
});

final acceptInvitationUseCaseProvider = Provider<AcceptInvitationUseCase>((ref) {
  return AcceptInvitationUseCase(ref.read(repositoryRepositoryProvider));
});

final rejectInvitationUseCaseProvider = Provider<RejectInvitationUseCase>((ref) {
  return RejectInvitationUseCase(ref.read(repositoryRepositoryProvider));
});

// ─── State ───

class RepositoryState {
  final bool isLoading;
  final String? repositoriesError; // For listing/fetching
  final String? actionError;       // For transient actions (invite, delete, etc)
  final List<RepositoryEntity> repositories;
  final RepositoryEntity? selectedRepository;
  final List<MemberEntity> members;
  final List<InvitationEntity> invitations;

  const RepositoryState({
    this.isLoading = false,
    this.repositoriesError,
    this.actionError,
    this.repositories = const [],
    this.selectedRepository,
    this.members = const [],
    this.invitations = const [],
  });

  RepositoryState copyWith({
    bool? isLoading,
    String? repositoriesError,
    String? actionError,
    List<RepositoryEntity>? repositories,
    RepositoryEntity? selectedRepository,
    List<MemberEntity>? members,
    List<InvitationEntity>? invitations,
    bool clearRepositoriesError = false,
    bool clearActionError = false,
  }) {
    return RepositoryState(
      isLoading: isLoading ?? this.isLoading,
      repositoriesError: clearRepositoriesError ? null : (repositoriesError ?? this.repositoriesError),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
      repositories: repositories ?? this.repositories,
      selectedRepository: selectedRepository ?? this.selectedRepository,
      members: members ?? this.members,
      invitations: invitations ?? this.invitations,
    );
  }

  List<RepositoryEntity> get ownedRepositories =>
      repositories.where((r) => r.ownerId.isNotEmpty).toList();
}

// ─── Notifier ───

class RepositoryNotifier extends StateNotifier<RepositoryState> {
  final GetRepositoriesUseCase _getRepositories;
  final GetRepositoryUseCase _getRepository;
  final CreateRepositoryUseCase _createRepository;
  final UpdateRepositoryUseCase _updateRepository;
  final DeleteRepositoryUseCase _deleteRepository;
  final AttachNoteUseCase _attachNote;
  final GetMembersUseCase _getMembers;
  final UpdateMemberRoleUseCase _updateMemberRole;
  final RemoveMemberUseCase _removeMember;
  final LeaveRepositoryUseCase _leaveRepository;
  final GetMyInvitationsUseCase _getMyInvitations;
  final SendInvitationUseCase _sendInvitation;
  final AcceptInvitationUseCase _acceptInvitation;
  final RejectInvitationUseCase _rejectInvitation;

  RepositoryNotifier({
    required GetRepositoriesUseCase getRepositories,
    required GetRepositoryUseCase getRepository,
    required CreateRepositoryUseCase createRepository,
    required UpdateRepositoryUseCase updateRepository,
    required DeleteRepositoryUseCase deleteRepository,
    required AttachNoteUseCase attachNote,
    required GetMembersUseCase getMembers,
    required UpdateMemberRoleUseCase updateMemberRole,
    required RemoveMemberUseCase removeMember,
    required LeaveRepositoryUseCase leaveRepository,
    required GetMyInvitationsUseCase getMyInvitations,
    required SendInvitationUseCase sendInvitation,
    required AcceptInvitationUseCase acceptInvitation,
    required RejectInvitationUseCase rejectInvitation,
  })  : _getRepositories = getRepositories,
        _getRepository = getRepository,
        _createRepository = createRepository,
        _updateRepository = updateRepository,
        _deleteRepository = deleteRepository,
        _attachNote = attachNote,
        _getMembers = getMembers,
        _updateMemberRole = updateMemberRole,
        _removeMember = removeMember,
        _leaveRepository = leaveRepository,
        _getMyInvitations = getMyInvitations,
        _sendInvitation = sendInvitation,
        _acceptInvitation = acceptInvitation,
        _rejectInvitation = rejectInvitation,
        super(const RepositoryState());

  // ── Repository CRUD ──

  Future<void> fetchRepositories() async {
    state = state.copyWith(isLoading: true, clearRepositoriesError: true);
    final result = await _getRepositories(NoParams());
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, repositoriesError: failure.message),
      (repos) => state = state.copyWith(isLoading: false, repositories: repos),
    );
  }

  Future<void> fetchRepository(String repositoryId) async {
    state = state.copyWith(isLoading: true, clearActionError: true);
    final result = await _getRepository(repositoryId);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, actionError: failure.message),
      (repo) =>
          state = state.copyWith(isLoading: false, selectedRepository: repo),
    );
  }

  Future<RepositoryEntity?> createRepository(
      CreateRepositoryRequest request) async {
    state = state.copyWith(isLoading: true);
    final result = await _createRepository(request);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, actionError: failure.message);
        return null;
      },
      (repo) {
        state = state.copyWith(
          isLoading: false,
          repositories: [...state.repositories, repo],
        );
        return repo;
      },
    );
  }

  Future<bool> updateRepository(
      String repositoryId, UpdateRepositoryRequest request) async {
    state = state.copyWith(isLoading: true);
    final result = await _updateRepository(
        UpdateRepositoryParams(repositoryId: repositoryId, request: request));
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, actionError: failure.message);
        return false;
      },
      (success) {
        state = state.copyWith(isLoading: false);
        if (success) fetchRepository(repositoryId);
        return success;
      },
    );
  }

  Future<bool> deleteRepository(String repositoryId) async {
    state = state.copyWith(isLoading: true);
    final result = await _deleteRepository(repositoryId);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, actionError: failure.message);
        return false;
      },
      (success) {
        if (success) {
          state = state.copyWith(
            isLoading: false,
            repositories: state.repositories
                .where((r) => r.id != repositoryId)
                .toList(),
          );
        } else {
          state = state.copyWith(isLoading: false);
        }
        return success;
      },
    );
  }

  Future<bool> attachNote(String repositoryId, String noteId) async {
    final result =
        await _attachNote(AttachNoteParams(repositoryId: repositoryId, noteId: noteId));
    return result.fold(
      (failure) {
        state = state.copyWith(actionError: failure.message);
        return false;
      },
      (success) => success,
    );
  }

  // ── Members ──

  Future<void> fetchMembers(String repositoryId) async {
    state = state.copyWith(isLoading: true);
    final result = await _getMembers(repositoryId);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, actionError: failure.message),
      (members) =>
          state = state.copyWith(isLoading: false, members: members),
    );
  }

  Future<bool> updateMemberRole(
      String repositoryId, String userId, int newRole) async {
    final result = await _updateMemberRole(UpdateMemberRoleParams(
        repositoryId: repositoryId, userId: userId, newRole: newRole));
    return result.fold(
      (failure) {
        state = state.copyWith(actionError: failure.message);
        return false;
      },
      (success) {
        if (success) fetchMembers(repositoryId);
        return success;
      },
    );
  }

  Future<bool> removeMember(String repositoryId, String userId) async {
    final result = await _removeMember(
        RemoveMemberParams(repositoryId: repositoryId, userId: userId));
    return result.fold(
      (failure) {
        state = state.copyWith(actionError: failure.message);
        return false;
      },
      (success) {
        if (success) {
          state = state.copyWith(
            members: state.members.where((m) => m.userId != userId).toList(),
          );
        }
        return success;
      },
    );
  }

  Future<bool> leaveRepository(String repositoryId) async {
    final result = await _leaveRepository(repositoryId);
    return result.fold(
      (failure) {
        state = state.copyWith(actionError: failure.message);
        return false;
      },
      (success) {
        if (success) {
          state = state.copyWith(
            repositories:
                state.repositories.where((r) => r.id != repositoryId).toList(),
          );
        }
        return success;
      },
    );
  }

  // ── Invitations ──

  Future<void> fetchMyInvitations() async {
    state = state.copyWith(isLoading: true);
    final result = await _getMyInvitations(NoParams());
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, actionError: failure.message),
      (invitations) =>
          state = state.copyWith(isLoading: false, invitations: invitations),
    );
  }

  Future<bool> sendInvitation(CreateInvitationRequest request) async {
    final result = await _sendInvitation(request);
    return result.fold(
      (failure) {
        state = state.copyWith(actionError: failure.message);
        return false;
      },
      (success) => success,
    );
  }

  Future<bool> acceptInvitation(String invitationId) async {
    final result = await _acceptInvitation(invitationId);
    return result.fold(
      (failure) {
        state = state.copyWith(actionError: failure.message);
        return false;
      },
      (success) {
        if (success) {
          state = state.copyWith(
            invitations:
                state.invitations.where((i) => i.id != invitationId).toList(),
          );
          fetchRepositories();
        }
        return success;
      },
    );
  }

  Future<bool> rejectInvitation(String invitationId) async {
    final result = await _rejectInvitation(invitationId);
    return result.fold(
      (failure) {
        state = state.copyWith(actionError: failure.message);
        return false;
      },
      (success) {
        if (success) {
          state = state.copyWith(
            invitations:
                state.invitations.where((i) => i.id != invitationId).toList(),
          );
        }
        return success;
      },
    );
  }

  void clearErrors() => state = state.copyWith(clearRepositoriesError: true, clearActionError: true);
}

// ─── Main Provider ───

final repositoryProvider =
    StateNotifierProvider<RepositoryNotifier, RepositoryState>((ref) {
  return RepositoryNotifier(
    getRepositories: ref.read(getRepositoriesUseCaseProvider),
    getRepository: ref.read(getRepositoryUseCaseProvider),
    createRepository: ref.read(createRepositoryUseCaseProvider),
    updateRepository: ref.read(updateRepositoryUseCaseProvider),
    deleteRepository: ref.read(deleteRepositoryUseCaseProvider),
    attachNote: ref.read(attachNoteUseCaseProvider),
    getMembers: ref.read(getMembersUseCaseProvider),
    updateMemberRole: ref.read(updateMemberRoleUseCaseProvider),
    removeMember: ref.read(removeMemberUseCaseProvider),
    leaveRepository: ref.read(leaveRepositoryUseCaseProvider),
    getMyInvitations: ref.read(getMyInvitationsUseCaseProvider),
    sendInvitation: ref.read(sendInvitationUseCaseProvider),
    acceptInvitation: ref.read(acceptInvitationUseCaseProvider),
    rejectInvitation: ref.read(rejectInvitationUseCaseProvider),
  );
});
