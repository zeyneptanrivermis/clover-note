using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Posts;

public class PostReport : BaseEntity
{
    public int PostId { get; set; }

    public int ReportedBy { get; set; }

    public string Reason { get; set; } = null!;

    public string Status { get; set; } = "pending";

    public DateTime CreatedAt { get; set; }
}
