using CleanArchitecture.Core.DTOs.User;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace CleanArchitecture.Infrastructure.Services;

public class UserService : IUserService
{
    private readonly IUserSearchRepository _searchRepository;
    private readonly IAuthenticatedUserService _authenticatedUser;
    private readonly ApplicationDbContext _dbContext;

    public UserService(
        IUserSearchRepository searchRepository, 
        IAuthenticatedUserService authenticatedUser,
        ApplicationDbContext dbContext)
    {
        _searchRepository = searchRepository;
        _authenticatedUser = authenticatedUser;
        _dbContext = dbContext;
    }

    public async Task<PagedResponse<UserSearchResultDto>> SearchUsersAsync(string query, int pageNumber, int pageSize)
    {
        var appUser = await _dbContext.AppUsers.FirstOrDefaultAsync(u => u.IdentityId == _authenticatedUser.UserId);
        var currentUserId = appUser?.Id ?? Guid.Empty;
        
        var (users, totalItems) = await _searchRepository.SearchUsersAsync(
            query, 
            pageNumber, 
            pageSize, 
            currentUserId);

        return new PagedResponse<UserSearchResultDto>(users.ToList(), pageNumber, pageSize)
        {
             // totalItems logic is usually handled by PagedResponse, but for simplicity we follow the current pattern
        };
    }
}
