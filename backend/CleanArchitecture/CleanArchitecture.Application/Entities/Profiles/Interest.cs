using System.Collections.Generic;
using CleanArchitecture.Core.Entities.Common;

namespace CleanArchitecture.Core.Entities.Profiles;

public class Interest : BaseEntity
{
    public string Name { get; set; } = null!;

    public ICollection<UserInterest> UserInterests { get; set; }
        = new List<UserInterest>();
}