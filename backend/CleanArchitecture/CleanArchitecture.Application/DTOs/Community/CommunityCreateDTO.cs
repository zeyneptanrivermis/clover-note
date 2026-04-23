using System;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Community
{
    public class CreateCommunityRequest
    {
        public string Name { get; set; }
        public string Description { get; set; }
        public string Category { get; set; }
        public VisibilityType Visibility { get; set; }
    }
}