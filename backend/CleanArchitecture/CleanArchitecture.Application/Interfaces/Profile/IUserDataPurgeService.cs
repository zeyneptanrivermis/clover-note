using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces;

public interface IUserDataPurgeService
{
    /// <summary>
    /// Permanently deletes all personal data, files, and identity records for a user (GDPR Article 17).
    /// </summary>
    Task<Response<bool>> HardDeleteUserAsync(Guid userId);

    /// <summary>
    /// Processes all soft-deleted users whose 15-day grace period has expired.
    /// </summary>
    Task<Response<int>> ProcessScheduledHardDeletesAsync();
}
