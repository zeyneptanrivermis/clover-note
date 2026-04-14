using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.DTOs.Notes;

public class ShareNoteDto
{
    public List<Guid> UserIds { get; set; } = new List<Guid>();
}
