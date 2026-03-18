using CleanArchitecture.Core.Entities.Auth;
using System;

namespace CleanArchitecture.Core.Entities.Repositories;

public class RepositoryMember
{
    public Guid RepositoryId { get; set; }

    public Guid UserId { get; set; }

    public string Role { get; set; } = "member";

    public DateTime JoinedAt { get; set; }

    public Repository Repository { get; set; } = null!;

    public User User { get; set; } = null!;
}
