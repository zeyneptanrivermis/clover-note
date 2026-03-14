using System;

namespace CleanArchitecture.Core.Entities.Common;

public abstract class AuditableEntity : BaseEntity
{
    public string CreatedBy { get; set; } =  null!;

    public DateTime Created { get; set; }= DateTime.UtcNow; 

    public string? LastModifiedBy { get; set; }

    public DateTime? LastModified { get; set; }
}