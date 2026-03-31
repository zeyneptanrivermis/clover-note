using CleanArchitecture.Core.DTOs.User;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace CleanArchitecture.Core.Interfaces;

public interface IUserSearchRepository
{
    Task<(IEnumerable<UserSearchResultDto> Users, int TotalCount)> SearchUsersAsync(
        string query, 
        int pageNumber, 
        int pageSize, 
        Guid currentUserId);
}
