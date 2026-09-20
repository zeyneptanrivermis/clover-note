import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiEndpoints {
  static bool get _isEmulator =>
      !kIsWeb && Platform.isAndroid && File('/dev/socket/qemu_pipe').existsSync();

  static String get serverUrl {
    if (kIsWeb) return 'http://127.0.0.1:5050';
    if (_isEmulator) return 'http://10.0.2.2:5050';
    return 'http://localhost:5050'; // replace with your local IP for physical device
  }

  static String get baseUrl => '$serverUrl/api/';

  static String getImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$serverUrl$cleanPath';
  }

  // Auth
  static const String authenticate = 'Account/authenticate';
  static const String register = 'Account/register';
  static const String confirmEmail = 'Account/confirm-email';
  static const String forgotPassword = 'Account/forgot-password';
  static const String resetPassword = 'Account/reset-password';
  static const String refreshToken = 'Account/refresh-token';
  static const String logout = 'Account/logout';

  // Profile
  static const String uploadAvatar = 'Profile/avatar';
  static const String uploadBanner = 'Profile/banner';
  static const String getProfile = 'Profile';
  static String userProfile(String userId) => 'Profile/$userId';
  static const String updateInterests = 'Profile/interests';
  static const String userInterests = 'Profile/interests';
  static const String deleteUser = 'Profile/delete-user';
  static const String defaultAvatars = 'Profile/default-avatars';
  static const String setDefaultAvatar = 'Profile/set-default-avatar';
  static const String universities = 'Enum/universities';
  static const String departments = 'Enum/departments';
  static const String interestsEnum = 'Enum/interests';
  static const String communityCategories = 'Enum/community-categories';

  // Follow
  static String follow(String userId) => 'Follow/$userId';
  static String unfollow(String userId) => 'Follow/$userId';
  static String followers(String userId) => 'Follow/$userId/followers';
  static String following(String userId) => 'Follow/$userId/following';
  static String followStatus(String userId) => 'Follow/$userId/status';
  static String removeFollower(String userId) => 'Follow/follower/$userId';
  static String acceptFollowRequest(String userId) => 'Follow/$userId/accept';
  static String rejectFollowRequest(String userId) => 'Follow/$userId/reject';
  static const String pendingFollowRequests = 'Follow/pending';

  // Notifications
  static const String notifications = 'Notification';
  static String markNotificationRead(String id) => 'Notification/$id/read';
  static const String markAllNotificationsRead = 'Notification/read-all';
  static const String unreadNotificationCount = 'Notification/unread-count';
  static const String registerNotification = 'Notification/register';

  // Users
  static const String searchUsers = 'Users/search';

  // Notes
  static const String notes = 'Notes';
  static const String createNote = 'Notes';
  static const String getNotes = 'Notes';
  static String openNote(String id) => 'Notes/$id/open';
  static String noteDetail(String id) => 'Notes/$id';
  static String updateNote(String id) => 'Notes/$id';
  static String deleteNote(String id) => 'Notes/$id';
  static String getComments(String noteId) => 'notes/$noteId/comments';
  static String addComment(String noteId) => 'notes/$noteId/comments';
  static String deleteComment(String noteId, String commentId) => 'notes/$noteId/comments/$commentId';
  static String likeNote(String id) => 'Notes/$id/like';
  static String viewNote(String id) => 'Notes/$id/view';
  static const String likedNotes = 'Notes/liked';
  static String notesByUser(String userId) => 'Notes/user/$userId';
  static String shareNote(String id) => 'Notes/$id/share';
  static String repositoryNotes(String repositoryId) => 'Notes/repository/$repositoryId';

  // Repositories
  static const String repositories = 'repositories';
  static String repositoryById(String id) => 'repositories/$id';
  static String userRepositories(String userId) => 'repositories/user/$userId';
  static String attachNoteToRepository(String repoId, String noteId) =>
      'repositories/$repoId/notes/$noteId';
  static String repositoryMembers(String repoId) =>
      'repositories/$repoId/members';
  static String updateMemberRole(String repoId, String userId) =>
      'repositories/$repoId/members/$userId/role';
  static String removeMember(String repoId, String userId) =>
      'repositories/$repoId/members/$userId';
  static String leaveRepository(String repoId) =>
      'repositories/$repoId/members/leave';

  // Repository Invitations
  static const String myInvitations = 'invitations/my';
  static const String sentInvitations = 'invitations/sent';
  static const String createInvitation = 'invitations';
  static String acceptInvitation(String id) => 'invitations/$id/accept';
  static String rejectInvitation(String id) => 'invitations/$id/reject';
  static String cancelInvitation(String id) => 'invitations/$id';

  // Collections
  static const String collections = 'Collections';
  static String collectionById(String id) => 'Collections/$id';
  static String collectionNotes(String id) => 'Collections/$id/notes';
  static String collectionNote(String collectionId, String noteId) =>
      'Collections/$collectionId/notes/$noteId';

  // Payment
  static const String setPricing = 'v1/Payment/set-pricing';
  static String deactivatePricing(int type, String resourceId) =>
      'v1/Payment/deactivate-pricing?type=$type&resourceId=$resourceId';
  static String getPricing(int type, String resourceId) =>
      'v1/Payment/get-pricing?type=$type&resourceId=$resourceId';
  static String createCheckoutSession(
          int type, String resourceId, String successUrl, String cancelUrl) =>
      'v1/Payment/create-checkout-session?type=$type&resourceId=$resourceId&successUrl=${Uri.encodeComponent(successUrl)}&cancelUrl=${Uri.encodeComponent(cancelUrl)}';
  static const String grantAccess = 'v1/Payment/grant-access';
  static String revokeAccess(String accessId) =>
      'v1/Payment/revoke-access/$accessId';
  static String verifySession(String sessionId) =>
      'v1/Payment/verify-session?sessionId=${Uri.encodeComponent(sessionId)}';
  static const String myAccessList = 'v1/Payment/my-access-list';
  static String resourceAccessList(int type, String resourceId) =>
      'v1/Payment/resource-access-list?type=$type&resourceId=$resourceId';

  // Community
  static const String communities = 'Community';
  static const String communityUpload = 'Community/upload';
  static String communityDetail(String id) => 'Community/$id';
  static String updateCommunity(String id) => 'Community/$id';
  static String joinCommunity(String id) => 'Community/$id/join';
  static String leaveCommunity(String id) => 'Community/$id/leave';
  static String communityStory(String id) => 'Community/$id/story';
  static String communityNotes(String id) => 'Notes/community/$id';
  static String communityRepositories(String id) => 'repositories/community/$id';
  static String communityRules(String id) => 'Community/$id/rules';

  // Community Invitation
  static String inviteToCommunity(String communityId, String userId) =>
      'community/$communityId/invite/$userId';
  static String acceptCommunityInvitation(String invitationId) =>
      'community/invitations/$invitationId/accept';
  static String declineCommunityInvitation(String invitationId) =>
      'community/invitations/$invitationId/decline';
  static const String myCommunityInvitations = 'community/invitations/my';
  static String cancelCommunityInvitation(String invitationId) =>
      'community/invitations/$invitationId';

  // Feed
  static String feedFollowing({String? cursor, int pageSize = 20}) {
    final baseUrl = 'Feed?pageSize=$pageSize';
    return cursor != null ? '$baseUrl&cursor=${Uri.encodeComponent(cursor)}' : baseUrl;
  }
  static const String feedTrending = 'Feed/trending';
  static const String feedForYou = 'Feed/for-you';
  static const String feedCommunity = 'Feed/community';

  // Messaging
  static const String conversations = 'conversations';
  static String openDirectConversation(String userId) => 'conversations/direct/$userId';
  static const String createGroup = 'conversations/groups';
  static String conversationById(String id) => 'conversations/$id';
  static String conversationMessages(String id) => 'conversations/$id/messages';
  static String sendMessage(String id) => 'conversations/$id/messages';
  static String editMessage(String id, String msgId) => 'conversations/$id/messages/$msgId';
  static String deleteMessage(String id, String msgId) => 'conversations/$id/messages/$msgId';
  static String markConversationRead(String id) => 'conversations/$id/read';
  static String addGroupMember(String id, String userId) => 'conversations/$id/members/$userId';
  static String removeGroupMember(String id, String userId) => 'conversations/$id/members/$userId';
  static String leaveConversation(String id) => 'conversations/$id/leave';
  static const String messageRequests = 'message-requests';
  static String acceptMessageRequest(String id) => 'message-requests/$id/accept';
  static String rejectMessageRequest(String id) => 'message-requests/$id/reject';

  // Community Member
  static String communityMembers(String communityId) =>
      'community/$communityId/members';
  static String changeCommunityMemberRole(String communityId, String userId) =>
      'community/$communityId/members/$userId/role';
  static String removeCommunityMember(String communityId, String userId) =>
      'community/$communityId/members/$userId';
  static String banCommunityMember(String communityId, String userId) =>
      'community/$communityId/members/$userId/ban';
  static String unbanCommunityMember(String communityId, String userId) =>
      'community/$communityId/members/$userId/unban';

  // NoteBookmark
  static String bookmarkNote(String noteId) => 'NoteBookmark/$noteId';
  static String removeBookmark(String noteId) => 'NoteBookmark/$noteId';
  static String isNoteBookmarked(String noteId) => 'NoteBookmark/$noteId/status';
  static const String myBookmarks = 'NoteBookmark/my-bookmarks';
  static String noteBookmarkCount(String noteId) => 'NoteBookmark/$noteId/count';

  // Contribution / Streak
  static const String myStreak = 'Contribution/streak';
  static String userStreak(String userId) => 'Contribution/$userId/streak';
  static const String activityRecent = 'Contribution/activity/recent';
  static String userActivity(String userId) => 'Contribution/$userId/activity';

  // Search
  static const String globalSearch = 'Search/global';
  static const String searchNotes = 'Notes/search';
  static const String searchCommunities = 'Community/search';

  // Posts
  static const String posts = 'Posts';
  static String postById(String id) => 'Posts/$id';
  static String communityPosts(String communityId) => 'Posts/community/$communityId';
  static String userPosts(String userId) => 'Posts/user/$userId';
  static String likePost(String id) => 'Posts/$id/like';
  static String viewPost(String id) => 'Posts/$id/view';
  static String pinPost(String id) => 'Posts/$id/pin';
  static String postComments(String id) => 'Posts/$id/comments';
  static String deletePostComment(String commentId) => 'Posts/comments/$commentId';
  static String likePostComment(String commentId) => 'Posts/comments/$commentId/like';
  static String voteOnPost(String id) => 'Posts/$id/vote';

  // Polls
  static const String polls = 'Polls';
  static String pollById(String postId) => 'Polls/$postId';
  static String communityPolls(String communityId) => 'Polls/community/$communityId';
  static String userPolls(String userId) => 'Polls/user/$userId';
  static String voteOnPoll(String postId) => 'Polls/$postId/vote';
  static String closePoll(String postId) => 'Polls/$postId/close';
  static String deletePoll(String postId) => 'Polls/$postId';
}
