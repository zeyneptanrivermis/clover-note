using System;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Payment;

/// <summary>
/// Sahip tarafından ücretsiz erişim izni verme isteği.
/// </summary>
public class GrantAccessDto
{
    /// <summary>İzin verilecek kaynak türü.</summary>
    public PaidResourceType ResourceType { get; set; }

    /// <summary>Note.Id veya Repository.Id</summary>
    public Guid ResourceId { get; set; }

    /// <summary>Erişim verilecek kullanıcının ID'si.</summary>
    public Guid TargetUserId { get; set; }
}
