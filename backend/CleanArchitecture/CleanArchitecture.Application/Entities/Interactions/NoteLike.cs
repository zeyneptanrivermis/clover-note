using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Notes;
using System;

namespace CleanArchitecture.Core.Entities.Interactions;

public class NoteLike
{
    public Guid UserId { get; set; }

    public Guid NoteId { get; set; }

    public DateTime CreatedAt { get; set; }

    public User User { get; set; } = null!;

    public Note Note { get; set; } = null!;
}
