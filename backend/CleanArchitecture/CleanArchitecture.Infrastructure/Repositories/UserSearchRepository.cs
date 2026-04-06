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

        var searchTerm = query.Trim();

        // 1. Query matching users using ILIKE on Name, Surname and UserName
        var usersQuery = from u in _dbContext.AppUsers.Include(u => u.Profile)
                         join identity in _dbContext.Users on u.IdentityId equals identity.Id
                         let follow = _dbContext.Follows.FirstOrDefault(f => f.FollowerId == currentUserId && f.FollowingId == u.Id)
<<<<<<< Updated upstream
                         where (EF.Functions.ILike(identity.UserName, "%" + searchTerm + "%")
                               || EF.Functions.ILike(u.Name, "%" + searchTerm + "%")
                               || EF.Functions.ILike(u.Surname, "%" + searchTerm + "%"))
                               && u.Id != currentUserId
=======
                         where u.Id != currentUserId && (EF.Functions.ToTsVector("turkish", u.Name + " " + u.Surname).Matches(EF.Functions.ToTsQuery("turkish", searchTerm + ":*"))
                               || EF.Functions.ILike(identity.UserName, "%" + searchTerm + "%")
                               || EF.Functions.ILike(u.Name, "%" + searchTerm + "%")
                               || EF.Functions.ILike(u.Surname, "%" + searchTerm + "%"))
>>>>>>> Stashed changes
                         select new UserSearchResultDto
                         {
                             Id = u.Id,
                             FullName = u.Name + " " + u.Surname,
                             UserName = identity.UserName ?? "",
                             AvatarUrl = u.Profile != null ? u.Profile.AvatarUrl : null,
                             FollowStatus = follow != null ? follow.Status : FollowStatus.None
                         };

        var totalCount = await usersQuery.CountAsync();
        
        var users = await usersQuery
            .OrderBy(u => u.FullName)
            .Skip((pageNumber - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        return (users, totalCount);
    }
}
