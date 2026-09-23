using System;
using System.Linq;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Infrastructure.Contexts;

namespace CleanArchitecture.Infrastructure.Services;

public class UserContext : IUserContext
{
    private readonly IAuthenticatedUserService _authenticatedUser;
    private readonly ApplicationDbContext _dbContext;

    public UserContext(
        IAuthenticatedUserService authenticatedUser,
        ApplicationDbContext dbContext)
    {
        _authenticatedUser = authenticatedUser;
        _dbContext = dbContext;
    }

    public Guid UserId
    {
        get
        {
            var identityId = _authenticatedUser.UserId;

            if (string.IsNullOrEmpty(identityId))
                throw new Exception("IdentityId not found");

            var user = _dbContext.AppUsers
                .FirstOrDefault(u => u.IdentityId == identityId);

            if (user == null)
            {
                var identityUser = _dbContext.Users.FirstOrDefault(u => u.Id == identityId);
                user = new CleanArchitecture.Core.Entities.Auth.User
                {
                    Name = identityUser?.UserName ?? "Super",
                    Surname = "Admin",
                    IdentityId = identityId,
                    IsActive = true,
                    CreatedBy = identityId,
                    Created = DateTime.UtcNow
                };
                _dbContext.AppUsers.Add(user);
                _dbContext.SaveChanges();

                var profile = new CleanArchitecture.Core.Entities.UserProfile
                {
                    UserId = user.Id,
                    Bio = "Sistem Yöneticisi",
                    CreatedBy = identityId,
                    Created = DateTime.UtcNow
                };
                _dbContext.Profiles.Add(profile);
                _dbContext.SaveChanges();
            }

            return user.Id;
        }
    }
}