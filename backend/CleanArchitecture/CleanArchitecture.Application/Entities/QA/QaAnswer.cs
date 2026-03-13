using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Posts;
using System;

namespace CleanArchitecture.Core.Entities.QA;

public class QaAnswer : AuditableEntity
{
    public int PostId { get; set; }

    public int UserId { get; set; }

    public string Content { get; set; } = null!;

    public int VoteCount { get; set; }

    public bool IsAccepted { get; set; }

    public bool IsDeleted { get; set; }

    public Post Post { get; set; } = null!;

    public User User { get; set; } = null!;
}
