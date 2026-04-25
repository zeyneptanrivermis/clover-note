using System;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Repositories
{
    public class RepositoryMemberDto{
        public Guid UserId { get; set; }
        public string? IdentityId { get; set; }
        public string UserName { get; set; } = null!;
        public string? FullName { get; set; }
        public string? AvatarUrl { get; set; }
        public string Email { get; set; } = null!;
        public Guid RepositoryId { get; set; }
        public string RepositoryName { get; set; } = null!;
        public RepositoryMemberRole Role { get; set; }
        public DateTime JoinedAt { get; set; }
    }
}