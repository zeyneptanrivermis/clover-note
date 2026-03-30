using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Communities;

public class CommunityJoinRequest : AuditableEntity
{
    public Guid CommunityId { get; set; }

    public Guid UserId { get; set; }

    public JoinRequestStatus Status { get; set; } = JoinRequestStatus.Pending;

    public DateTime? ReviewedAt { get; set; }

    public Guid? ReviewedBy { get; set; }
}
