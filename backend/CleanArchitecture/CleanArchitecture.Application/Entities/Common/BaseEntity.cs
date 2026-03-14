using System;

namespace CleanArchitecture.Core.Entities.Common;

public abstract class BaseEntity
{
    public Guid Id { get; set; }
}