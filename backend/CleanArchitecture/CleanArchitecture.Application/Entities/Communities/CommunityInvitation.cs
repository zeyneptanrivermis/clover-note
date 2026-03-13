using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Communities;

public class CommunityInvitation : BaseEntity
{
    public int CommunityId { get; set; }

    public int InvitedUserId { get; set; }

    public int InvitedBy { get; set; }

    public string Status { get; set; } = "pending";

    public DateTime ExpiresAt { get; set; }
}
