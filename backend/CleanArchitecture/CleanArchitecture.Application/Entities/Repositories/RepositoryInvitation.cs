using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Repositories;

public class RepositoryInvitation : BaseEntity
{
    public Guid RepositoryId { get; set; }

    public Guid InvitedUserId { get; set; }

    public Guid InvitedBy { get; set; }

    public RepositoryMemberRole Role { get; set; } = RepositoryMemberRole.Member;

    public InvitationStatus Status { get; set; } = InvitationStatus.Pending;

    public DateTime ExpiresAt { get; set; }

    public Repository Repository { get; set; } = null!;

    public User? InvitedUser { get; set; }
    public User? Inviter { get; set; }
}
