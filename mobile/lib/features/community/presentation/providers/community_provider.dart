import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api/dio_client.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/community_remote_data_source.dart';
import '../../data/repositories/community_repository_impl.dart';
import '../../domain/entities/community_entity.dart';
import '../../domain/entities/community_member_entity.dart';
import '../../domain/entities/community_invitation_entity.dart';
import '../../domain/repositories/i_community_repository.dart';
import '../../domain/usecases/get_communities_usecase.dart';
import '../../domain/usecases/get_community_detail_usecase.dart';
import '../../domain/usecases/create_community_usecase.dart';
import '../../domain/usecases/delete_community_usecase.dart';
import '../../domain/usecases/join_community_usecase.dart';
import '../../domain/usecases/leave_community_usecase.dart';
import '../../domain/usecases/invite_user_usecase.dart';
import '../../domain/usecases/accept_invitation_usecase.dart';
import '../../domain/usecases/decline_invitation_usecase.dart';
import '../../domain/usecases/get_my_invitations_usecase.dart';
import '../../domain/usecases/cancel_invitation_usecase.dart';
import '../../domain/usecases/get_community_members_usecase.dart';
import '../../domain/usecases/change_member_role_usecase.dart';
import '../../domain/usecases/remove_member_usecase.dart';
import '../../domain/usecases/ban_member_usecase.dart';
import '../../domain/usecases/unban_member_usecase.dart';
import '../../domain/usecases/upload_image_usecase.dart';
import '../../domain/usecases/update_community_story_usecase.dart';
import '../../domain/usecases/update_community_usecase.dart';
import '../../domain/entities/community_rule_entity.dart';
import '../../domain/usecases/get_community_rules_usecase.dart';
import '../../domain/usecases/update_community_rules_usecase.dart';

// ─── Dependency Injection ───

final communityRemoteDataSourceProvider = Provider<CommunityRemoteDataSource>((ref) {
  return CommunityRemoteDataSourceImpl(dio: DioClient.instance.dio);
});

final communityRepositoryProvider = Provider<ICommunityRepository>((ref) {
  return CommunityRepositoryImpl(
    remoteDataSource: ref.read(communityRemoteDataSourceProvider),
  );
});

final getCommunitiesUseCaseProvider = Provider<GetCommunitiesUseCase>((ref) {
  return GetCommunitiesUseCase(ref.read(communityRepositoryProvider));
});

final getCommunityDetailUseCaseProvider = Provider<GetCommunityDetailUseCase>((ref) {
  return GetCommunityDetailUseCase(ref.read(communityRepositoryProvider));
});

final createCommunityUseCaseProvider = Provider<CreateCommunityUseCase>((ref) {
  return CreateCommunityUseCase(ref.read(communityRepositoryProvider));
});

final deleteCommunityUseCaseProvider = Provider<DeleteCommunityUseCase>((ref) {
  return DeleteCommunityUseCase(ref.read(communityRepositoryProvider));
});

final joinCommunityUseCaseProvider = Provider<JoinCommunityUseCase>((ref) {
  return JoinCommunityUseCase(ref.read(communityRepositoryProvider));
});

final leaveCommunityUseCaseProvider = Provider<LeaveCommunityUseCase>((ref) {
  return LeaveCommunityUseCase(ref.read(communityRepositoryProvider));
});

final inviteUserUseCaseProvider = Provider<InviteUserUseCase>((ref) {
  return InviteUserUseCase(ref.read(communityRepositoryProvider));
});

final acceptCommunityInvitationUseCaseProvider = Provider<AcceptCommunityInvitationUseCase>((ref) {
  return AcceptCommunityInvitationUseCase(ref.read(communityRepositoryProvider));
});

final declineCommunityInvitationUseCaseProvider = Provider<DeclineCommunityInvitationUseCase>((ref) {
  return DeclineCommunityInvitationUseCase(ref.read(communityRepositoryProvider));
});

final getMyCommunityInvitationsUseCaseProvider = Provider<GetMyCommunityInvitationsUseCase>((ref) {
  return GetMyCommunityInvitationsUseCase(ref.read(communityRepositoryProvider));
});

final cancelCommunityInvitationUseCaseProvider = Provider<CancelCommunityInvitationUseCase>((ref) {
  return CancelCommunityInvitationUseCase(ref.read(communityRepositoryProvider));
});

final getCommunityMembersUseCaseProvider = Provider<GetCommunityMembersUseCase>((ref) {
  return GetCommunityMembersUseCase(ref.read(communityRepositoryProvider));
});

final changeMemberRoleUseCaseProvider = Provider<ChangeMemberRoleUseCase>((ref) {
  return ChangeMemberRoleUseCase(ref.read(communityRepositoryProvider));
});

final removeCommunityMemberUseCaseProvider = Provider<RemoveCommunityMemberUseCase>((ref) {
  return RemoveCommunityMemberUseCase(ref.read(communityRepositoryProvider));
});

final banMemberUseCaseProvider = Provider<BanMemberUseCase>((ref) {
  return BanMemberUseCase(ref.read(communityRepositoryProvider));
});

final unbanMemberUseCaseProvider = Provider<UnbanMemberUseCase>((ref) {
  return UnbanMemberUseCase(ref.read(communityRepositoryProvider));
});

final uploadImageUseCaseProvider = Provider<UploadImageUseCase>((ref) {
  return UploadImageUseCase(ref.read(communityRepositoryProvider));
});

final updateCommunityStoryUseCaseProvider = Provider<UpdateCommunityStoryUseCase>((ref) {
  return UpdateCommunityStoryUseCase(ref.read(communityRepositoryProvider));
});

final updateCommunityUseCaseProvider = Provider<UpdateCommunityUseCase>((ref) {
  return UpdateCommunityUseCase(ref.read(communityRepositoryProvider));
});

final getCommunityRulesUseCaseProvider = Provider<GetCommunityRulesUseCase>((ref) {
  return GetCommunityRulesUseCase(ref.read(communityRepositoryProvider));
});

final updateCommunityRulesUseCaseProvider = Provider<UpdateCommunityRulesUseCase>((ref) {
  return UpdateCommunityRulesUseCase(ref.read(communityRepositoryProvider));
});

// ─── State ───

class CommunityState {
  final bool isLoading;
  final String? error;
  final String? actionError;
  final List<CommunityEntity> communities;
  final CommunityEntity? selectedCommunity;
  final List<CommunityMemberEntity> members;
  final List<CommunityInvitationEntity> invitations;
  final List<CommunityRuleEntity> rules;
  final bool rulesLoading;

  const CommunityState({
    this.isLoading = false,
    this.error,
    this.actionError,
    this.communities = const [],
    this.selectedCommunity,
    this.members = const [],
    this.invitations = const [],
    this.rules = const [],
    this.rulesLoading = false,
  });

  CommunityState copyWith({
    bool? isLoading,
    String? error,
    String? actionError,
    List<CommunityEntity>? communities,
    CommunityEntity? selectedCommunity,
    List<CommunityMemberEntity>? members,
    List<CommunityInvitationEntity>? invitations,
    List<CommunityRuleEntity>? rules,
    bool? rulesLoading,
    bool clearError = false,
    bool clearActionError = false,
  }) {
    return CommunityState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
      communities: communities ?? this.communities,
      selectedCommunity: selectedCommunity ?? this.selectedCommunity,
      members: members ?? this.members,
      invitations: invitations ?? this.invitations,
      rules: rules ?? this.rules,
      rulesLoading: rulesLoading ?? this.rulesLoading,
    );
  }
}

// ─── Notifier ───

class CommunityNotifier extends StateNotifier<CommunityState> {
  final GetCommunitiesUseCase _getCommunities;
  final GetCommunityDetailUseCase _getCommunityDetail;
  final CreateCommunityUseCase _createCommunity;
  final DeleteCommunityUseCase _deleteCommunity;
  final JoinCommunityUseCase _joinCommunity;
  final LeaveCommunityUseCase _leaveCommunity;
  final InviteUserUseCase _inviteUser;
  final AcceptCommunityInvitationUseCase _acceptInvitation;
  final DeclineCommunityInvitationUseCase _declineInvitation;
  final GetMyCommunityInvitationsUseCase _getMyInvitations;
  final CancelCommunityInvitationUseCase _cancelInvitation;
  final GetCommunityMembersUseCase _getMembers;
  final ChangeMemberRoleUseCase _changeRole;
  final RemoveCommunityMemberUseCase _removeMember;
  final BanMemberUseCase _banMember;
  final UnbanMemberUseCase _unbanMember;
  final UploadImageUseCase _uploadImage;
  final UpdateCommunityStoryUseCase _updateCommunityStory;
  final UpdateCommunityUseCase _updateCommunity;
  final GetCommunityRulesUseCase _getCommunityRules;
  final UpdateCommunityRulesUseCase _updateCommunityRules;

  CommunityNotifier({
    required GetCommunitiesUseCase getCommunities,
    required GetCommunityDetailUseCase getCommunityDetail,
    required CreateCommunityUseCase createCommunity,
    required DeleteCommunityUseCase deleteCommunity,
    required JoinCommunityUseCase joinCommunity,
    required LeaveCommunityUseCase leaveCommunity,
    required InviteUserUseCase inviteUser,
    required AcceptCommunityInvitationUseCase acceptInvitation,
    required DeclineCommunityInvitationUseCase declineInvitation,
    required GetMyCommunityInvitationsUseCase getMyInvitations,
    required CancelCommunityInvitationUseCase cancelInvitation,
    required GetCommunityMembersUseCase getMembers,
    required ChangeMemberRoleUseCase changeRole,
    required RemoveCommunityMemberUseCase removeMember,
    required BanMemberUseCase banMember,
    required UnbanMemberUseCase unbanMember,
    required UploadImageUseCase uploadImage,
    required UpdateCommunityStoryUseCase updateCommunityStory,
    required UpdateCommunityUseCase updateCommunity,
    required GetCommunityRulesUseCase getCommunityRules,
    required UpdateCommunityRulesUseCase updateCommunityRules,
  })  : _getCommunityRules = getCommunityRules,
        _updateCommunityRules = updateCommunityRules,
        _uploadImage = uploadImage,
        _updateCommunityStory = updateCommunityStory,
        _updateCommunity = updateCommunity,
        _getCommunities = getCommunities,
        _getCommunityDetail = getCommunityDetail,
        _createCommunity = createCommunity,
        _deleteCommunity = deleteCommunity,
        _joinCommunity = joinCommunity,
        _leaveCommunity = leaveCommunity,
        _inviteUser = inviteUser,
        _acceptInvitation = acceptInvitation,
        _declineInvitation = declineInvitation,
        _getMyInvitations = getMyInvitations,
        _cancelInvitation = cancelInvitation,
        _getMembers = getMembers,
        _changeRole = changeRole,
        _removeMember = removeMember,
        _banMember = banMember,
        _unbanMember = unbanMember,
        super(const CommunityState());

  // ── Community Actions ──

  Future<void> fetchCommunities() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _getCommunities(NoParams());
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (communities) => state = state.copyWith(isLoading: false, communities: communities),
    );
  }

  Future<void> fetchCommunityDetail(String id) async {
    state = state.copyWith(isLoading: true, clearActionError: true);
    final result = await _getCommunityDetail(id);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, actionError: failure.message),
      (community) => state = state.copyWith(isLoading: false, selectedCommunity: community),
    );
  }

  Future<CommunityEntity?> createCommunity({
    required String name,
    required String description,
    required int category,
    required int visibility,
    String? avatarUrl,
    String? bannerUrl,
  }) async {
    state = state.copyWith(isLoading: true);
    final result = await _createCommunity(CreateCommunityParams(
      name: name,
      description: description,
      category: category,
      visibility: visibility,
      avatarUrl: avatarUrl,
      bannerUrl: bannerUrl,
    ));
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, actionError: failure.message);
        return null;
      },
      (community) {
        state = state.copyWith(
          isLoading: false,
          communities: [...state.communities, community],
        );
        return community;
      },
    );
  }

  Future<bool> deleteCommunity(String id) async {
    state = state.copyWith(isLoading: true);
    final result = await _deleteCommunity(id);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, actionError: failure.message);
        return false;
      },
      (success) {
        if (success) {
          state = state.copyWith(
            isLoading: false,
            communities: state.communities.where((c) => c.id != id).toList(),
          );
        } else {
          state = state.copyWith(isLoading: false);
        }
        return success;
      },
    );
  }

  Future<bool> joinCommunity(String id) async {
    state = state.copyWith(isLoading: true);
    final result = await _joinCommunity(id);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, actionError: failure.message);
        return false;
      },
      (success) {
        state = state.copyWith(isLoading: false);
        if (success) fetchCommunities();
        return success;
      },
    );
  }

  Future<bool> leaveCommunity(String id) async {
    state = state.copyWith(isLoading: true);
    final result = await _leaveCommunity(id);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, actionError: failure.message);
        return false;
      },
      (success) {
        state = state.copyWith(isLoading: false);
        if (success) fetchCommunities();
        return success;
      },
    );
  }

  // ── Invitations ──

  Future<void> fetchMyInvitations() async {
    state = state.copyWith(isLoading: true);
    final result = await _getMyInvitations(NoParams());
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, actionError: failure.message),
      (invitations) => state = state.copyWith(isLoading: false, invitations: invitations),
    );
  }

  Future<bool> inviteUser(String communityId, String userId, int role) async {
    final result = await _inviteUser(InviteUserParams(
      communityId: communityId,
      userId: userId,
      role: role,
    ));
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
            invitations: state.invitations.where((i) => i.id != invitationId).toList(),
          );
          fetchCommunities();
        }
        return success;
      },
    );
  }

  Future<bool> declineInvitation(String invitationId) async {
    final result = await _declineInvitation(invitationId);
    return result.fold(
      (failure) {
        state = state.copyWith(actionError: failure.message);
        return false;
      },
      (success) {
        if (success) {
          state = state.copyWith(
            invitations: state.invitations.where((i) => i.id != invitationId).toList(),
          );
        }
        return success;
      },
    );
  }

  Future<bool> cancelInvitation(String invitationId) async {
    final result = await _cancelInvitation(invitationId);
    return result.fold(
      (failure) {
        state = state.copyWith(actionError: failure.message);
        return false;
      },
      (success) => success,
    );
  }

  // ── Members ──

  Future<void> fetchMembers(String communityId) async {
    state = state.copyWith(isLoading: true);
    final result = await _getMembers(communityId);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, actionError: failure.message),
      (members) => state = state.copyWith(isLoading: false, members: members),
    );
  }

  Future<bool> changeRole(String communityId, String userId, int role) async {
    final result = await _changeRole(ChangeMemberRoleParams(
      communityId: communityId,
      userId: userId,
      role: role,
    ));
    return result.fold(
      (failure) {
        state = state.copyWith(actionError: failure.message);
        return false;
      },
      (success) {
        if (success) fetchMembers(communityId);
        return success;
      },
    );
  }

  Future<bool> removeMember(String communityId, String userId) async {
    final result = await _removeMember(RemoveCommunityMemberParams(
      communityId: communityId,
      userId: userId,
    ));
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

  Future<bool> banMember(String communityId, String userId, String reason) async {
    final result = await _banMember(BanMemberParams(
      communityId: communityId,
      userId: userId,
      reason: reason,
    ));
    return result.fold(
      (failure) {
        state = state.copyWith(actionError: failure.message);
        return false;
      },
      (success) {
        if (success) fetchMembers(communityId);
        return success;
      },
    );
  }

  Future<bool> unbanMember(String communityId, String userId) async {
    final result = await _unbanMember(UnbanMemberParams(
      communityId: communityId,
      userId: userId,
    ));
    return result.fold(
      (failure) {
        state = state.copyWith(actionError: failure.message);
        return false;
      },
      (success) {
        if (success) fetchMembers(communityId);
        return success;
      },
    );
  }

  Future<String?> uploadImage(String filePath) async {
    state = state.copyWith(isLoading: true);
    final result = await _uploadImage(filePath);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, actionError: failure.message);
        return null;
      },
      (url) {
        state = state.copyWith(isLoading: false);
        return url;
      },
    );
  }

  Future<bool> postStory(String communityId, String filePath) async {
    state = state.copyWith(isLoading: true);

    final uploadResult = await _uploadImage(filePath);
    if (uploadResult.isLeft()) {
      final failure = uploadResult.fold((l) => l, (r) => null)!;
      state = state.copyWith(isLoading: false, actionError: failure.message);
      return false;
    }

    final url = uploadResult.fold((l) => '', (r) => r);
    final updateResult = await _updateCommunityStory(
      UpdateCommunityStoryParams(communityId: communityId, storyUrl: url),
    );

    return updateResult.fold(
      (failure) {
        state = state.copyWith(isLoading: false, actionError: failure.message);
        return false;
      },
      (success) {
        fetchCommunityDetail(communityId);
        state = state.copyWith(isLoading: false);
        return success;
      },
    );
  }

  Future<bool> updateCommunity({
    required String id,
    String? name,
    String? description,
    int? category,
    int? visibility,
    String? avatarUrl,
    String? bannerUrl,
  }) async {
    state = state.copyWith(isLoading: true);
    final result = await _updateCommunity(UpdateCommunityParams(
      id: id,
      name: name,
      description: description,
      category: category,
      visibility: visibility,
      avatarUrl: avatarUrl,
      bannerUrl: bannerUrl,
    ));
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, actionError: failure.message);
        return false;
      },
      (success) {
        if (success) fetchCommunityDetail(id);
        state = state.copyWith(isLoading: false);
        return success;
      },
    );
  }

  // ── Rules ──

  Future<void> fetchRules(String communityId) async {
    state = state.copyWith(rulesLoading: true);
    final result = await _getCommunityRules(communityId);
    result.fold(
      (failure) => state = state.copyWith(rulesLoading: false, actionError: failure.message),
      (rules) => state = state.copyWith(rulesLoading: false, rules: rules),
    );
  }

  Future<bool> updateRules(String communityId, List<UpdateCommunityRuleRequest> rules) async {
    state = state.copyWith(rulesLoading: true);
    final result = await _updateCommunityRules(UpdateCommunityRulesParams(
      communityId: communityId,
      rules: rules,
    ));
    return result.fold(
      (failure) {
        state = state.copyWith(rulesLoading: false, actionError: failure.message);
        return false;
      },
      (success) {
        if (success) fetchRules(communityId);
        state = state.copyWith(rulesLoading: false);
        return success;
      },
    );
  }

  void clearErrors() => state = state.copyWith(clearError: true, clearActionError: true);
}

// ─── Main Provider ───

final communityProvider = StateNotifierProvider<CommunityNotifier, CommunityState>((ref) {
  return CommunityNotifier(
    getCommunities: ref.read(getCommunitiesUseCaseProvider),
    getCommunityDetail: ref.read(getCommunityDetailUseCaseProvider),
    createCommunity: ref.read(createCommunityUseCaseProvider),
    deleteCommunity: ref.read(deleteCommunityUseCaseProvider),
    joinCommunity: ref.read(joinCommunityUseCaseProvider),
    leaveCommunity: ref.read(leaveCommunityUseCaseProvider),
    inviteUser: ref.read(inviteUserUseCaseProvider),
    acceptInvitation: ref.read(acceptCommunityInvitationUseCaseProvider),
    declineInvitation: ref.read(declineCommunityInvitationUseCaseProvider),
    getMyInvitations: ref.read(getMyCommunityInvitationsUseCaseProvider),
    cancelInvitation: ref.read(cancelCommunityInvitationUseCaseProvider),
    getMembers: ref.read(getCommunityMembersUseCaseProvider),
    changeRole: ref.read(changeMemberRoleUseCaseProvider),
    removeMember: ref.read(removeCommunityMemberUseCaseProvider),
    banMember: ref.read(banMemberUseCaseProvider),
    unbanMember: ref.read(unbanMemberUseCaseProvider),
    uploadImage: ref.read(uploadImageUseCaseProvider),
    updateCommunityStory: ref.read(updateCommunityStoryUseCaseProvider),
    updateCommunity: ref.read(updateCommunityUseCaseProvider),
    getCommunityRules: ref.read(getCommunityRulesUseCaseProvider),
    updateCommunityRules: ref.read(updateCommunityRulesUseCaseProvider),
  );
});
