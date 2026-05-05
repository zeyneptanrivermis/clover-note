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
        try 
        {
            var appUser = await _dbContext.AppUsers.FirstOrDefaultAsync(u => u.IdentityId == _authenticatedUser.UserId);
            var currentUserId = appUser?.Id ?? Guid.Empty;

            Console.WriteLine($"[UserService] Searching for users with query: '{query}'");
            var (users, totalItems) = await _searchRepository.SearchUsersAsync(
                query, 
                pageNumber, 
                pageSize, 
                currentUserId);
            
            var userList = users.ToList();
            Console.WriteLine($"[UserService] Found {userList.Count} users.");

            return new PagedResponse<UserSearchResultDto>(userList, pageNumber, pageSize);
        }
        catch (Exception ex)
        {
            Console.WriteLine($"[UserService] ERROR during search: {ex.Message}");
            Console.WriteLine(ex.StackTrace);
            throw;
        }
    }
}
