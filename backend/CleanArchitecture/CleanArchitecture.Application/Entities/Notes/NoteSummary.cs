using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Notes;

public class NoteSummary : AuditableEntity
{
    public Guid NoteId { get; set; }

    public string SummaryText { get; set; } = null!;

    public string Language { get; set; } = "tr";

    public Note Note { get; set; } = null!;
}
