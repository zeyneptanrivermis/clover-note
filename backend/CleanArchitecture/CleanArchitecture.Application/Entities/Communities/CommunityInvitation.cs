using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Communities;

public class CommunityInvitation : BaseEntity
{
    public Guid CommunityId { get; set; }

    public Guid InvitedUserId { get; set; }

    public Guid InvitedBy { get; set; }

    public string Status { get; set; } = "pending";

    public DateTime ExpiresAt { get; set; }
}
