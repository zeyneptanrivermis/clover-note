using CleanArchitecture.Core.Entities.Auth;
using System;

namespace CleanArchitecture.Core.Entities.Polls;

public class PollVote
{
    public Guid UserId { get; set; }

    public Guid PollOptionId { get; set; }

    public DateTime VotedAt { get; set; }

    public User User { get; set; } = null!;
}
