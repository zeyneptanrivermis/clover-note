using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Community
{
    public class UpdateCommunityRequest
    {
        public string? Name { get; set; }
        public string? Description { get; set; }
        public CommunityCategory? Category { get; set; }
        public VisibilityType? Visibility { get; set; }
        public string? AvatarUrl { get; set; }
        public string? BannerUrl { get; set; }
    }
}
