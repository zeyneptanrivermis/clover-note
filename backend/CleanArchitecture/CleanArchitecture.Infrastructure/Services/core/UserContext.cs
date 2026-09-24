using System;
using System.Linq;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.Exceptions;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Infrastructure.Contexts;

namespace CleanArchitecture.Infrastructure.Services;

public class UserContext : IUserContext
{
    private readonly IAuthenticatedUserService _authenticatedUser;
    private readonly ApplicationDbContext _dbContext;
    private Guid? _cachedUserId;

    public UserContext(
        IAuthenticatedUserService authenticatedUser,
        ApplicationDbContext dbContext)
    {
        _authenticatedUser = authenticatedUser;
        _dbContext = dbContext;
    }

    public string? IdentityId => _authenticatedUser.UserId;

    public Guid UserId
    {
        get
        {
            if (_cachedUserId.HasValue)
                return _cachedUserId.Value;

            var identityId = _authenticatedUser.UserId;

            if (string.IsNullOrWhiteSpace(identityId))
                throw new UnauthorizedAccessException("User identity could not be verified from token.");

            var user = _dbContext.AppUsers
                .FirstOrDefault(u => u.IdentityId == identityId);

            if (user == null)
                throw new UnauthorizedAccessException($"No application account found for identity '{identityId}'.");

            _cachedUserId = user.Id;
            return user.Id;
        }
    }
}