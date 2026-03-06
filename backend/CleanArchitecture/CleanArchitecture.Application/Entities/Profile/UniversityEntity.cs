using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace CleanArchitecture.Core.Entities;

public class University : BaseEntity
{
    [Required]
    [MaxLength(255)]
    public string Name { get; set; } = null!;

    // Navigation properties
    public ICollection<Department> Departments { get; set; } = new List<Department>();
    public ICollection<UserProfile> Profiles { get; set; } = new List<UserProfile>();
}