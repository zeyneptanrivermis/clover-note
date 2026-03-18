using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Repositories;

public class RepositoryInvitation : BaseEntity
{
    public Guid RepositoryId { get; set; }

    public Guid InvitedUserId { get; set; }

    public Guid InvitedBy { get; set; }

    public string Role { get; set; } = "member";

    public string Status { get; set; } = "pending";

    public DateTime ExpiresAt { get; set; }

    public Repository Repository { get; set; } = null!;

    public User InvitedUser { get; set; } = null!;
}
