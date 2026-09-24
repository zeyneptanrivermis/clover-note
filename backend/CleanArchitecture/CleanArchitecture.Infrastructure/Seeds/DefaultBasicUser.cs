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
    public static class DefaultBasicUser
    {
        public static async Task SeedAsync(
            UserManager<ApplicationUser> userManager,
            RoleManager<IdentityRole> roleManager,
            ApplicationDbContext dbContext)
        {
            var defaultUser = new ApplicationUser
            {
                UserName = "basicuser",
                Email = "basicuser@gmail.com",
                EmailConfirmed = true,
                PhoneNumberConfirmed = true
            };

            var user = await userManager.FindByEmailAsync(defaultUser.Email);
            if (user == null)
            {
                await userManager.CreateAsync(defaultUser, "123Pa$$word!");
                await userManager.AddToRoleAsync(defaultUser, Roles.Basic.ToString());
                user = defaultUser;
            }

            var domainUser = await dbContext.AppUsers.FirstOrDefaultAsync(u => u.IdentityId == user.Id);
            if (domainUser == null)
            {
                domainUser = new CleanArchitecture.Core.Entities.Auth.User
                {
                    Name = "Basic",
                    Surname = "User",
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
                    Bio = "Temel Kullanıcı",
                    CreatedBy = user.Id,
                    Created = DateTime.UtcNow
                });
                await dbContext.SaveChangesAsync();
            }
        }
    }
}
