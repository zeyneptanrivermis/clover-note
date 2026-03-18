using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Comments;

public class CommentReport : BaseEntity
{
    public Guid CommentId { get; set; }

    public Guid ReportedBy { get; set; }

    public string Reason { get; set; } = null!;

    public string Status { get; set; } = "pending";

    public DateTime CreatedAt { get; set; }
}
