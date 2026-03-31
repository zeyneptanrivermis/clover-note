using CleanArchitecture.Core.DTOs.Account;
using Microsoft.AspNetCore.Identity;
using System;
using System.Collections.Generic;

namespace CleanArchitecture.Infrastructure.Models
{
    public class ApplicationUser : IdentityUser{
        public string IdentityId => Id;
    }

}
