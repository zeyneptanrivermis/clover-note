#nullable enable
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.Contribution;

public class ContributionService : IContributionService
{
    private readonly ApplicationDbContext _context;

    public ContributionService(ApplicationDbContext context)
    {
        _context = context;
    }

    public async Task<ContributionStreakDto> GetStreakAsync(Guid userId, int days = 90)
    {
        var startDate = DateTime.UtcNow.Date.AddDays(-days);
        var today = DateTime.UtcNow.Date;

        var noteDates = await _context.Notes
            .Where(n => n.CreatorId == userId && n.DeletedAt == null && n.Created >= startDate)
            .Select(n => n.Created.Date)
            .ToListAsync();

        var postDates = await _context.Posts
            .Where(p => p.UserId == userId && p.DeletedAt == null && p.Created >= startDate)
            .Select(p => p.Created.Date)
            .ToListAsync();

        var noteCommentDates = await _context.Comments
            .Where(c => c.UserId == userId && c.DeletedAt == null && c.Created >= startDate)
            .Select(c => c.Created.Date)
            .ToListAsync();

        var postCommentDates = await _context.PostComments
            .Where(pc => pc.UserId == userId && pc.DeletedAt == null && pc.Created >= startDate)
            .Select(pc => pc.Created.Date)
            .ToListAsync();

        var repositoryDates = await _context.Repositories
            .Where(r => r.OwnerId == userId && r.DeletedAt == null && r.Created >= startDate)
            .Select(r => r.Created.Date)
            .ToListAsync();

        var byNote = noteDates.GroupBy(d => d).ToDictionary(g => g.Key, g => g.Count());
        var byPost = postDates.GroupBy(d => d).ToDictionary(g => g.Key, g => g.Count());
        var byComment = noteCommentDates.Concat(postCommentDates)
            .GroupBy(d => d).ToDictionary(g => g.Key, g => g.Count());
        var byRepository = repositoryDates.GroupBy(d => d).ToDictionary(g => g.Key, g => g.Count());

        var history = new List<ContributionDayDto>();
        for (var date = startDate; date <= today; date = date.AddDays(1))
        {
            var noteCount = byNote.GetValueOrDefault(date);
            var postCount = byPost.GetValueOrDefault(date);
            var commentCount = byComment.GetValueOrDefault(date);
            var repoCount = byRepository.GetValueOrDefault(date);
            var total = noteCount + postCount + commentCount + repoCount;
            history.Add(new ContributionDayDto(date, total, noteCount, postCount, commentCount, repoCount));
        }

        var dateSet = history.Where(d => d.Count > 0).Select(d => d.Date).ToHashSet();

        var currentStreak = 0;
        var checkDate = today;
        while (dateSet.Contains(checkDate))
        {
            currentStreak++;
            checkDate = checkDate.AddDays(-1);
        }

        var bestStreak = 0;
        var tempStreak = 0;
        DateTime? prevDate = null;
        foreach (var day in history)
        {
            if (day.Count > 0)
            {
                tempStreak = (prevDate != null && day.Date == prevDate.Value.AddDays(1)) ? tempStreak + 1 : 1;
                if (tempStreak > bestStreak) bestStreak = tempStreak;
                prevDate = day.Date;
            }
            else
            {
                tempStreak = 0;
                prevDate = null;
            }
        }

        var todayCount = history.FirstOrDefault(d => d.Date == today)?.Count ?? 0;

        return new ContributionStreakDto(currentStreak, bestStreak, todayCount, history);
    }
}
