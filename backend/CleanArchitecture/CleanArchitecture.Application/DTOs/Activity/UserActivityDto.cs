using System;

namespace CleanArchitecture.Core.DTOs.Activity;

public class UserActivityDto
{
    /// <summary>NoteAdded | RepositoryCreated | PostCreated</summary>
    public string Type { get; set; } = null!;
    public Guid ResourceId { get; set; }
    public string Title { get; set; } = null!;
    public DateTime CreatedAt { get; set; }
}
