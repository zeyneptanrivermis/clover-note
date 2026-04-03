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
                throw new Exception("User not found");

            return user.Id;
        }
    }
}