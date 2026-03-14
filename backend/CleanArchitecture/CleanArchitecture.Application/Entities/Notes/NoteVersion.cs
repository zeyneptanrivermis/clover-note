using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Notes;

public class NoteVersion : BaseEntity
{
    public Guid NoteId { get; set; }

    public int VersionNumber { get; set; }

    public string FileUrl { get; set; } = null!;

    public Guid CreatedBy { get; set; }

    public DateTime CreatedAt { get; set; }

    public Note Note { get; set; } = null!;

    public User Creator { get; set; } = null!;
}
