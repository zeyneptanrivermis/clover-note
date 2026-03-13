using CleanArchitecture.Core.Entities.Auth;
using System;

namespace CleanArchitecture.Core.Entities.Polls;

public class PollVote
{
    public int UserId { get; set; }

    public int PollOptionId { get; set; }

    public DateTime VotedAt { get; set; }

    public User User { get; set; } = null!;
}
