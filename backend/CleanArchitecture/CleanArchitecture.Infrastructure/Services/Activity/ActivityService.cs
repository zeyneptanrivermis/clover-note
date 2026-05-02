using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Activity;
using CleanArchitecture.Core.Interfaces.Activity;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.Activity;

public class ActivityService : IActivityService
{
    private readonly ApplicationDbContext _db;

    public ActivityService(ApplicationDbContext db) => _db = db;

    public async Task<List<UserActivityDto>> GetRecentActivitiesAsync(Guid userId, int limit = 5)
    {
        limit = Math.Clamp(limit, 1, 20);

        var notes = await _db.Notes
            .Where(n => n.CreatorId == userId && n.DeletedAt == null)
            .OrderByDescending(n => n.Created)
            .Take(limit)
            .Select(n => new UserActivityDto
            {
                Type = "NoteAdded",
                ResourceId = n.Id,
                Title = n.Title,
                CreatedAt = n.Created
            })
            .ToListAsync();

        var repos = await _db.Repositories
            .Where(r => r.OwnerId == userId && r.DeletedAt == null)
            .OrderByDescending(r => r.Created)
            .Take(limit)
            .Select(r => new UserActivityDto
            {
                Type = "RepositoryCreated",
                ResourceId = r.Id,
                Title = r.Name,
                CreatedAt = r.Created
            })
            .ToListAsync();

        var posts = await _db.Posts
            .Where(p => p.UserId == userId && p.DeletedAt == null)
            .OrderByDescending(p => p.Created)
            .Take(limit)
            .Select(p => new UserActivityDto
            {
                Type = "PostCreated",
                ResourceId = p.Id,
                Title = p.Title,
                CreatedAt = p.Created
            })
            .ToListAsync();

        return notes.Concat(repos).Concat(posts)
            .OrderByDescending(a => a.CreatedAt)
            .Take(limit)
            .ToList();
    }
}
