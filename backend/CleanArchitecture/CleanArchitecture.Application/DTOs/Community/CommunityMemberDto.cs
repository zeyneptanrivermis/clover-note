using System;

namespace CleanArchitecture.Core.DTOs.Community
{
    public class CommunityMemberDto
    {
        public Guid UserId { get; set; }
        public string UserName { get; set; } = string.Empty;
        public string? FullName { get; set; }
        public string? AvatarUrl { get; set; }
        public int Role { get; set; }
        public DateTime JoinedAt { get; set; }
        public bool IsBanned { get; set; }
        public string? BanReason { get; set; }
    }
}
