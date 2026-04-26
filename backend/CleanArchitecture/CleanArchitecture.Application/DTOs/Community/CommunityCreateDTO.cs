using System;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Community
{
    public class CreateCommunityRequest
    {
        public string Name { get; set; }
        public string Description { get; set; }
        public CommunityCategory Category { get; set; }
        public VisibilityType Visibility { get; set; }
        public string? AvatarUrl { get; set; }
        public string? BannerUrl { get; set; }
        public string? StoryUrl { get; set; }
    }
}