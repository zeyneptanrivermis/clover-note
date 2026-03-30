using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Repositories;

public class RepositoryMember
{
    public Guid RepositoryId { get; set; }

    public Guid UserId { get; set; }

    public RepositoryMemberRole Role { get; set; } = RepositoryMemberRole.Member;

    public DateTime JoinedAt { get; set; }

    public Repository Repository { get; set; } = null!;

    public User User { get; set; } = null!;
}
