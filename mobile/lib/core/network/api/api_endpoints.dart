class ApiEndpoints {
  static const String serverUrl = 'http://10.0.2.2:5000';
  static const String baseUrl = '$serverUrl/api/';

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

  // Follow
  static String follow(String userId) => 'Follow/$userId';
  static String unfollow(String userId) => 'Follow/$userId';
  static String followers(String userId) => 'Follow/$userId/followers';
  static String following(String userId) => 'Follow/$userId/following';
  static String followStatus(String userId) => 'Follow/$userId/status';
  static String removeFollower(String userId) => 'Follow/follower/$userId';

  // Notifications
  static const String notifications = 'Notification';
  static String markNotificationRead(String id) => 'Notification/$id/read';
  static const String markAllNotificationsRead = 'Notification/read-all';
  static const String unreadNotificationCount = 'Notification/unread-count';

  // Users
  static const String searchUsers = 'Users/search';

  // Notes
  static const String notes = 'Notes';
  static const String createNote = 'Notes';
  static const String getNotes = 'Notes';
  static String openNote(String id) => 'Notes/$id/open';
  static String updateNote(String id) => 'Notes/$id';
  static String deleteNote(String id) => 'Notes/$id';

  // Repositories
  static const String repositories = 'repositories';
  static String repositoryById(String id) => 'repositories/$id';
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
  static const String createInvitation = 'invitations';
  static String acceptInvitation(String id) => 'invitations/$id/accept';
  static String rejectInvitation(String id) => 'invitations/$id/reject';
}








