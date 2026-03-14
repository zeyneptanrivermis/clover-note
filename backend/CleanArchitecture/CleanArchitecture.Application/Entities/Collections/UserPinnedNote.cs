using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Notes;

namespace CleanArchitecture.Core.Entities.Collections;

public class UserPinnedNote
{
    public Guid UserId { get; set; }

    public Guid NoteId { get; set; }

    public int OrderIndex { get; set; }

    public User User { get; set; } = null!;

    public Note Note { get; set; } = null!;
}
