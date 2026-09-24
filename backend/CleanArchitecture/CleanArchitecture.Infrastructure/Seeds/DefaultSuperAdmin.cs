using System;
using CleanArchitecture.Core.Entities;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Infrastructure.Contexts;
using CleanArchitecture.Infrastructure.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using System.Linq;
using System.Threading.Tasks;

namespace CleanArchitecture.Infrastructure.Seeds
{
    public static class DefaultSuperAdmin
    {
        public static async Task SeedAsync(
            UserManager<ApplicationUser> userManager,
            RoleManager<IdentityRole> roleManager,
            ApplicationDbContext dbContext)
        {
            var defaultUser = new ApplicationUser
            {
                UserName = "superadmin",
                Email = "superadmin@gmail.com",
                EmailConfirmed = true,
                PhoneNumberConfirmed = true
            };

            var user = await userManager.FindByEmailAsync(defaultUser.Email);
            if (user == null)
            {
                await userManager.CreateAsync(defaultUser, "123Pa$$word!");
                await userManager.AddToRoleAsync(defaultUser, Roles.Basic.ToString());
                await userManager.AddToRoleAsync(defaultUser, Roles.Moderator.ToString());
                await userManager.AddToRoleAsync(defaultUser, Roles.Admin.ToString());
                await userManager.AddToRoleAsync(defaultUser, Roles.SuperAdmin.ToString());
                user = defaultUser;
            }

            var domainUser = await dbContext.AppUsers.FirstOrDefaultAsync(u => u.IdentityId == user.Id);
            if (domainUser == null)
            {
                domainUser = new CleanArchitecture.Core.Entities.Auth.User
                {
                    Name = "Super",
                    Surname = "Admin",
                    IdentityId = user.Id,
                    IsActive = true,
                    CreatedBy = user.Id,
                    Created = DateTime.UtcNow
                };
                dbContext.AppUsers.Add(domainUser);
                await dbContext.SaveChangesAsync();

                dbContext.Profiles.Add(new UserProfile
                {
                    UserId = domainUser.Id,
                    Bio = "Sistem Yöneticisi",
                    CreatedBy = user.Id,
                    Created = DateTime.UtcNow
                });
                await dbContext.SaveChangesAsync();
            }
        }
    }
}
