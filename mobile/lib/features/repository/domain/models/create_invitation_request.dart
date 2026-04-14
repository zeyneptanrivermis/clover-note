class CreateInvitationRequest {
  final String repositoryId;
  final String invitedUserName;
  final int role;

  const CreateInvitationRequest({
    required this.repositoryId,
    required this.invitedUserName,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
        'repositoryId': repositoryId,
        'invitedUserName': invitedUserName,
        'role': role,
      };
}
