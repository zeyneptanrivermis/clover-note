#nullable enable
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace CleanArchitecture.Core.Interfaces;

public record ContributionDayDto(
    DateTime Date,
    int Count,
    int NoteCount,
    int PostCount,
    int CommentCount,
    int RepositoryCount
);

public record ContributionStreakDto(
    int CurrentStreak,
    int BestStreak,
    int TodayCount,
    List<ContributionDayDto> History
);

public interface IContributionService
{
    Task<ContributionStreakDto> GetStreakAsync(Guid userId, int days = 90);
}
