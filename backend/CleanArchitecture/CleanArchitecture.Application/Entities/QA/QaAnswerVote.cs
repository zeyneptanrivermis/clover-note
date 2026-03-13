using System;

namespace CleanArchitecture.Core.Entities.QA;

public class QaAnswerVote
{
    public int UserId { get; set; }

    public int AnswerId { get; set; }

    public int VoteValue { get; set; }

    public DateTime CreatedAt { get; set; }
}
