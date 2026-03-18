using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Notes;
using System;

namespace CleanArchitecture.Core.Entities.Interactions;

public class NoteView : BaseEntity
{
    public Guid NoteId { get; set; }

    public Guid UserId { get; set; }

    public DateTime ViewedAt { get; set; }

    public Note Note { get; set; } = null!;

    public User User { get; set; } = null!;
}
