using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.DTOs.DirectMessages;

public class CreateGroupDto
{
    public string Name { get; set; } = string.Empty;
    public string? AvatarUrl { get; set; }
    public bool IsSubscriptionRequired { get; set; }
    // Only mutually followed users may be invited
    public List<Guid> MemberUserIds { get; set; } = new();
}
