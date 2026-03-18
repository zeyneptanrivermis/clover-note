using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Posts;
using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.Entities.Polls;

public class Poll : BaseEntity
{
    public Guid PostId { get; set; }

    public string Question { get; set; } = null!;

    public bool IsMultipleChoice { get; set; }

    public DateTime? EndsAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public Post Post { get; set; } = null!;

    public ICollection<PollOption> Options { get; set; }
        = new List<PollOption>();
}
