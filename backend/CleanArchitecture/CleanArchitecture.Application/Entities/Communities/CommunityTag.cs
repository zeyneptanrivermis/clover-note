using System;

namespace CleanArchitecture.Core.Entities.Communities;

public class CommunityTag
{
    public Guid CommunityId { get; set; }

    public Guid TagId { get; set; }
}
