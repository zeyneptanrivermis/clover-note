using System;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Repositories
{   
    public class RepositoryListDto
    {
        public Guid Id { get; set; }
        public string Name { get; set; } = null!;
        public string? Description { get; set; }
        public VisibilityType Visibility { get; set; } = VisibilityType.Public;
        public int NoteCount { get; set; }
        public int MemberCount { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}