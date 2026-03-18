using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Posts;

public class PostReport : BaseEntity
{
    public Guid PostId { get; set; }

    public Guid ReportedBy { get; set; }

    public string Reason { get; set; } = null!;

    public string Status { get; set; } = "pending";

    public DateTime CreatedAt { get; set; }
}
