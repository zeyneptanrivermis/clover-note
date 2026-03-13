using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Notes;
using System;

namespace CleanArchitecture.Core.Entities.Interactions;

public class NoteView : BaseEntity
{
    public int NoteId { get; set; }

    public int UserId { get; set; }

    public DateTime ViewedAt { get; set; }

    public Note Note { get; set; } = null!;

    public User User { get; set; } = null!;
}
