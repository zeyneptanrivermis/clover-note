using CleanArchitecture.Core.Entities.Notes;
using System;

namespace CleanArchitecture.Core.Entities.Collections;

public class CollectionNote
{
    public int CollectionId { get; set; }

    public int NoteId { get; set; }

    public DateTime AddedAt { get; set; }

    public DateTime? DeletedAt { get; set; }

    public Collection Collection { get; set; } = null!;

    public Note Note { get; set; } = null!;
}
