using System;

namespace CleanArchitecture.Core.Entities.Common;

public interface ISoftDeletable
{
    public DateTime? DeletedAt { get; set; }
}
