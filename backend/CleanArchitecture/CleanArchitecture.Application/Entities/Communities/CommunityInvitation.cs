using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Communities;

public class CommunityInvitation : BaseEntity
{
    public Guid CommunityId { get; set; }

    public Guid InvitedUserId { get; set; }

    public Guid InvitedBy { get; set; }

    public InvitationStatus Status { get; set; } = InvitationStatus.Pending;

    public CommunityMemberRole InvitedRole { get; set; } = CommunityMemberRole.Member;

    public DateTime ExpiresAt { get; set; }
}
