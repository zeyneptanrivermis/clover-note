using System;
using System.Threading.Tasks;
using System.Collections.Generic;
using System.Linq;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Core.Entities.Interactions;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Interfaces.Notes;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Application.Services{
    public class NoteBookmarkService : INoteBookmarkService
    {
        private readonly ApplicationDbContext _context;

        public NoteBookmarkService(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task<bool> BookmarkNoteAsync(Guid userId, Guid noteId)
        {
            // Check if note exists
            var noteExists = await _context.Notes.AnyAsync(n => n.Id == noteId);
            if (!noteExists)
                return false;

            // Check if already bookmarked
            var exists = await _context.Set<NoteBookmark>()
                .AnyAsync(b => b.UserId == userId && b.NoteId == noteId);
            
            if (exists)
                return true; // Already bookmarked

            var bookmark = new NoteBookmark
            {
                UserId = userId,
                NoteId = noteId,
                SavedAt = DateTime.UtcNow
            };

            _context.Set<NoteBookmark>().Add(bookmark);
            await _context.SaveChangesAsync();
            
            return true;
        }

        public async Task<bool> RemoveBookmarkAsync(Guid userId, Guid noteId)
        {
            var bookmark = await _context.Set<NoteBookmark>()
                .FirstOrDefaultAsync(b => b.UserId == userId && b.NoteId == noteId);

            if (bookmark == null)
                return false;

            _context.Set<NoteBookmark>().Remove(bookmark);
            await _context.SaveChangesAsync();
            
            return true;
        }

        public async Task<bool> IsBookmarkedAsync(Guid userId, Guid noteId)
        {
            return await _context.Set<NoteBookmark>()
                .AnyAsync(b => b.UserId == userId && b.NoteId == noteId);
        }

        public async Task<IEnumerable<NoteBookmark>> GetUserBookmarksAsync(Guid userId, int page = 1, int pageSize = 20)
        {
            return await _context.Set<NoteBookmark>()
                .Where(b => b.UserId == userId)  // Where'i en başa al
                .Include(b => b.Note)
                    .ThenInclude(n => n.Creator)
                .OrderByDescending(b => b.SavedAt)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .ToListAsync();
        }

        public async Task<int> GetBookmarkCountAsync(Guid noteId)
        {
            return await _context.Set<NoteBookmark>()
                .CountAsync(b => b.NoteId == noteId);
        }
    }

}