using System;

namespace CleanArchitecture.Core.DTOs.Community
{
    public class CommunityDto
    {
        public Guid Id { get; set; }
        public string Name { get; set; }
        public string Description { get; set; }
        public string? AvatarUrl { get; set; }
        public string? BannerUrl { get; set; }
        public string? StoryUrl { get; set; }
        public int CategoryId { get; set; }
        public string Category { get; set; }
        public int MemberCount { get; set; }
        public string Visibility { get; set; }
        public Guid OwnerId { get; set; }
        public string OwnerName { get; set; }
        public bool IsJoined { get; set; }
        public int? UserRole { get; set; } // 1=Member, 2=Moderator, 3=Admin, 4=Owner
    }
}
