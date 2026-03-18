using CleanArchitecture.Core.DTOs.Account;
using Microsoft.AspNetCore.Identity;
using System;
using System.Collections.Generic;

namespace CleanArchitecture.Infrastructure.Models
{
    public class ApplicationUser : IdentityUser{
        public string FirstName { get; set; } = null!;
        public string LastName { get; set; } = null!;
        public bool IsActive { get; set; } = true;
        public string IdentityId => Id; // alias, okunabilirlik için
        public DateTime? DeletedAt { get; set; }
}
}
