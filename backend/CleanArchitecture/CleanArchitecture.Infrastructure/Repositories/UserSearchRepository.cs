using CleanArchitecture.Core.DTOs.User;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace CleanArchitecture.Infrastructure.Repositories;

public class UserSearchRepository : IUserSearchRepository
{
    private readonly ApplicationDbContext _dbContext;

    public UserSearchRepository(ApplicationDbContext dbContext)
    {
        _dbContext = dbContext;
    }

    public async Task<(IEnumerable<UserSearchResultDto> Users, int TotalCount)> SearchUsersAsync(
        string query, 
        int pageNumber, 
        int pageSize, 
        Guid currentUserId)
    {
        if (string.IsNullOrWhiteSpace(query))
            return (new List<UserSearchResultDto>(), 0);

        var searchTerm = query.Trim().ToLower();

        // Use a simpler query structure to avoid translation issues
        var usersQuery = from u in _dbContext.AppUsers
                         join identity in _dbContext.Users on u.IdentityId equals identity.Id
                         where (identity.UserName.ToLower().Contains(searchTerm)
                               || u.Name.ToLower().Contains(searchTerm)
                               || u.Surname.ToLower().Contains(searchTerm))
                         select new {
                             u.Id,
                             u.Name,
                             u.Surname,
                             UserName = identity.UserName ?? "",
                             AvatarUrl = _dbContext.Profiles.Where(p => p.UserId == u.Id).Select(p => p.AvatarUrl).FirstOrDefault()
                         };

        var totalCount = await usersQuery.CountAsync();
        
        var results = await usersQuery
            .OrderBy(u => u.Name)
            .Skip((pageNumber - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        var users = results.Select(u => new UserSearchResultDto
        {
            Id = u.Id,
            FullName = (u.Name ?? "") + " " + (u.Surname ?? ""),
            UserName = u.UserName,
            AvatarUrl = u.AvatarUrl,
            FollowStatus = FollowStatus.None // Simplified for debugging
        });

        return (users, totalCount);
    }
}
