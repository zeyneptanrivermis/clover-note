using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Notes;

public class NoteSummary : BaseEntity
{
    public Guid NoteId { get; set; }

    public string SummaryText { get; set; } = null!;

    public string Language { get; set; } = "tr";

    public DateTime CreatedAt { get; set; }

    public Note Note { get; set; } = null!;
}
