using CleanArchitecture.Core.Entities.Common;
using System.Collections.Generic;

namespace CleanArchitecture.Core.Entities.Notes;

public class Tag : BaseEntity
{
    public string Name { get; set; } = null!;

    public ICollection<NoteTag> NoteTags { get; set; }
        = new List<NoteTag>();
}
