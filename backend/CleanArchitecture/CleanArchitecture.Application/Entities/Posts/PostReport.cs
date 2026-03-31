using System;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Posts;

public class PostReport : AuditableEntity
{
    public Guid PostId { get; set; }

    public Guid ReportedBy { get; set; }

    public string Reason { get; set; } = null!;

    public ReportStatus Status { get; set; } = ReportStatus.Pending;
}
