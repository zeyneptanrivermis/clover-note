using System;

namespace CleanArchitecture.Core.Entities.QA;

public class QaAnswerVote
{
    public Guid UserId { get; set; }

    public Guid AnswerId { get; set; }

    public int VoteValue { get; set; }

    public DateTime CreatedAt { get; set; }
}
