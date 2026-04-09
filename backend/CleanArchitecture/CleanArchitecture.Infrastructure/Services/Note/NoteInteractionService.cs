using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.Entities.Interactions;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Interfaces.Notes;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.Note;

public class NoteInteractionService : INoteInteractionService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly IUserContext _userContext;
    private readonly INotificationService _notificationService;

    public NoteInteractionService(
        ApplicationDbContext dbContext,
        IUserContext userContext,
        INotificationService notificationService)
    {
        _dbContext = dbContext;
        _userContext = userContext;
        _notificationService = notificationService;
    }

    public async Task<Response<object>> ToggleLikeAsync(Guid noteId)
    {
        var userId = _userContext.UserId;

        var note = await _dbContext.Notes
            .FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);

        if (note == null) return new Response<object>("Note not found");

        var existingLike = await _dbContext.NoteLikes
            .FirstOrDefaultAsync(l => l.NoteId == noteId && l.UserId == userId);

        bool isLiked;
        if (existingLike != null)
        {
            _dbContext.NoteLikes.Remove(existingLike);
            isLiked = false;
        }
        else
        {
            await _dbContext.NoteLikes.AddAsync(new NoteLike
            {
                NoteId = noteId,
                UserId = userId,
                CreatedAt = DateTime.UtcNow
            });
            isLiked = true;

            if (note.CreatorId != userId)
            {
                var currentUser = await _dbContext.AppUsers.FindAsync(userId);
                var actorName = currentUser != null ? $"{currentUser.Name} {currentUser.Surname}" : "Bir kullanıcı";

                await _notificationService.CreateNotificationAsync(
                    userId: note.CreatorId,
                    actorId: userId,
                    type: "NoteLiked",
                    title: "Notun Beğenildi!",
                    message: $"{actorName}, \"{note.Title}\" isimli notunu beğendi.",
                    referenceType: "Note",
                    referenceId: noteId
                );
            }
        }

        await _dbContext.SaveChangesAsync();

        var count = await _dbContext.NoteLikes.CountAsync(l => l.NoteId == noteId);

        return new Response<object>(new { isLiked, count });
    }

    public async Task<Response<object>> RecordViewAsync(Guid noteId)
    {
        var userId = _userContext.UserId;
        var today = DateTime.UtcNow.Date;

        var alreadyViewedToday = await _dbContext.NoteViews
            .AnyAsync(v => v.NoteId == noteId && v.UserId == userId && v.ViewedAt >= today);

        if (!alreadyViewedToday)
        {
            await _dbContext.NoteViews.AddAsync(new NoteView
            {
                Id = Guid.NewGuid(),
                NoteId = noteId,
                UserId = userId,
                ViewedAt = DateTime.UtcNow
            });
            await _dbContext.SaveChangesAsync();
        }

        return new Response<object>(true);
    }
}
