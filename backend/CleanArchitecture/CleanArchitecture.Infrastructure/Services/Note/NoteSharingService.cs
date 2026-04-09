using System;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Notes;
using CleanArchitecture.Core.Entities.Notes;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Interfaces.Notes;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.Note;

public class NoteSharingService : INoteSharingService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly IUserContext _userContext;
    private readonly INotificationService _notificationService;

    public NoteSharingService(
        ApplicationDbContext dbContext,
        IUserContext userContext,
        INotificationService notificationService)
    {
        _dbContext = dbContext;
        _userContext = userContext;
        _notificationService = notificationService;
    }

    public async Task<Response<object>> ShareNoteAsync(Guid noteId, ShareNoteDto dto)
    {
        var userId = _userContext.UserId;

        var note = await _dbContext.Notes
            .Include(n => n.Permissions)
            .FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);

        if (note == null)
            return new Response<object>("Note not found");

        if (note.CreatorId != userId)
            return new Response<object>("Unauthorized");

        if (note.Visibility != CleanArchitecture.Core.Enums.VisibilityType.Shared)
            return new Response<object>("Note must be \"Shared\" to invite people");

        var currentPermissions = note.Permissions.ToList();

        var toRemove = currentPermissions.Where(p => !dto.UserIds.Contains(p.InvitedUserId)).ToList();
        if (toRemove.Any())
            _dbContext.NotePermissions.RemoveRange(toRemove);

        var existingUserIds = currentPermissions.Select(p => p.InvitedUserId).ToList();
        var toAdd = dto.UserIds.Where(id => !existingUserIds.Contains(id)).ToList();

        if (toAdd.Any())
        {
            var validUserIds = await _dbContext.AppUsers
                .Where(u => toAdd.Contains(u.Id) && u.IsActive && u.DeletedAt == null)
                .Select(u => u.Id)
                .ToListAsync();

            foreach (var uid in validUserIds)
            {
                _dbContext.NotePermissions.Add(new NotePermission
                {
                    NoteId = noteId,
                    InvitedUserId = uid,
                    InvitedByUserId = userId
                });

                await _notificationService.CreateNotificationAsync(
                    userId: uid,
                    actorId: userId,
                    type: "NoteShared",
                    title: "Bir not sizinle paylaşıldı",
                    message: $"{note.Title} isimli not sizinle paylaşıldı. Bir göz atın!",
                    referenceType: "Note",
                    referenceId: noteId
                );
            }
        }

        await _dbContext.SaveChangesAsync();

        return new Response<object>(new { id = noteId }, "Note shared successfully");
    }
}
