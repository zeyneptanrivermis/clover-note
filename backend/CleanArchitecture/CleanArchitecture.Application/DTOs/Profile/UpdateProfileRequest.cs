using System.Collections.Generic;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Profile;

public class UpdateProfileRequest
{
    public string? Name { get; set; }
    public string? Surname { get; set; }
    public string? Bio { get; set; }
    public Universite? Universite { get; set; }
    public Departman? Departman { get; set; }
    public List<Interests>? Interests { get; set; }
    public bool? IsPrivate { get; set; }
}
