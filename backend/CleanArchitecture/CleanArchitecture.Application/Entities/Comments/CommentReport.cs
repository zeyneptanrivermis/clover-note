using System;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Comments;

public class CommentReport : AuditableEntity
{
    public Guid CommentId { get; set; }

    public Guid ReportedBy { get; set; }

    public string Reason { get; set; } = null!;

    public ReportStatus Status { get; set; } = ReportStatus.Pending;

    public Guid? ResolvedBy { get; set; }

    public DateTime? ResolvedAt { get; set; }

    public string? ActionNotes { get; set; }
}
