using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace CleanArchitecture.Core.Entities;

public class Department : BaseEntity
{
    [Required]
    public int UniversityId { get; set; }

    [Required]
    [MaxLength(255)]
    public string Name { get; set; } = null!;

    // Navigation properties
    public University University { get; set; } = null!;
    public ICollection<UserProfile> Profiles { get; set; } = new List<UserProfile>();
}    