using System;
using CleanArchitecture.Core.Entities.Common;

namespace CleanArchitecture.Core.Entities.Polls;

public class PollOption : BaseEntity
{
    public Guid PollId { get; set; }

    public string OptionText { get; set; } = null!;

    public int VoteCount { get; set; }

    public Poll Poll { get; set; } = null!;
}
