using System;

namespace CleanArchitecture.Core.DTOs.Notes;

public class RepositoryListDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = null!;
    public string? Description { get; set; }
    public string Visibility { get; set; } = null!;
    public int NoteCount { get; set; }
    public int MemberCount { get; set; }
    public DateTime CreatedAt { get; set; }
}
