class InvitationEntity {
  final String id;
  final String repositoryId;
  final String repositoryName;
  final String invitedByName;
  final String? invitedByAvatarUrl;
  final int role;
  final int status;
  final DateTime createdAt;

  const InvitationEntity({
    required this.id,
    required this.repositoryId,
    required this.repositoryName,
    required this.invitedByName,
    this.invitedByAvatarUrl,
    required this.role,
    required this.status,
    required this.createdAt,
  });

  String get roleName {
    switch (role) {
      case 2:
        return 'Editör';
      case 3:
        return 'Görüntüleyici';
      default:
        return 'Bilinmiyor';
    }
  }

  String get statusName {
    switch (status) {
      case 1:
        return 'Beklemede';
      case 2:
        return 'Kabul Edildi';
      case 3:
        return 'Reddedildi';
      case 4:
        return 'Süresi Doldu';
      default:
        return 'Bilinmiyor';
    }
  }

  bool get isPending => status == 1;
}
