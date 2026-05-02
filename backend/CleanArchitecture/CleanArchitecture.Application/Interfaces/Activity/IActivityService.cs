using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Activity;

namespace CleanArchitecture.Core.Interfaces.Activity;

public interface IActivityService
{
    Task<List<UserActivityDto>> GetRecentActivitiesAsync(Guid userId, int limit = 5);
}
