#nullable enable
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Entities.Collections;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace CleanArchitecture.Infrastructure.Services;

public class CollectionService : ICollectionService
{
    private readonly ApplicationDbContext _context;

    public CollectionService(ApplicationDbContext context)
    {
        _context = context;
    }

    public async Task<IEnumerable<Collection>> GetUserCollectionsAsync(Guid userId)
    {
        return await _context.Collections
            .Where(c => c.UserId == userId)
            .Include(c => c.Notes)
                .ThenInclude(cn => cn.Note)
            .OrderByDescending(c => c.Created)
            .ToListAsync();
    }

    public async Task<Collection?> GetCollectionByIdAsync(Guid collectionId)
    {
        return await _context.Collections
            .Include(c => c.Notes)
                .ThenInclude(cn => cn.Note)
            .FirstOrDefaultAsync(c => c.Id == collectionId);
    }

    public async Task<Guid> CreateCollectionAsync(Guid userId, string name, bool isPublic = false)
    {
        var collection = new Collection
        {
            UserId = userId,
            Name = name,
            IsPublic = isPublic
        };

        _context.Collections.Add(collection);
        await _context.SaveChangesAsync();

        return collection.Id;
    }

    public async Task<bool> DeleteCollectionAsync(Guid userId, Guid collectionId)
    {
        var collection = await _context.Collections
            .FirstOrDefaultAsync(c => c.Id == collectionId && c.UserId == userId);

        if (collection == null) return false;

        _context.Collections.Remove(collection);
        await _context.SaveChangesAsync();
        return true;
    }

    public async Task<bool> AddNoteToCollectionAsync(Guid userId, Guid collectionId, Guid noteId)
    {
        // Verify ownership of collection
        var collection = await _context.Collections
            .AnyAsync(c => c.Id == collectionId && c.UserId == userId);
        
        if (!collection) return false;

        // Check if already in collection
        var exists = await _context.CollectionNotes
            .AnyAsync(cn => cn.CollectionId == collectionId && cn.NoteId == noteId);
        
        if (exists) return true;

        var collectionNote = new CollectionNote
        {
            CollectionId = collectionId,
            NoteId = noteId,
            AddedAt = DateTime.UtcNow
        };

        _context.CollectionNotes.Add(collectionNote);
        await _context.SaveChangesAsync();
        return true;
    }

    public async Task<bool> RemoveNoteFromCollectionAsync(Guid userId, Guid collectionId, Guid noteId)
    {
        var collectionNote = await _context.CollectionNotes
            .FirstOrDefaultAsync(cn => cn.CollectionId == collectionId && cn.NoteId == noteId);

        if (collectionNote == null) return false;

        _context.CollectionNotes.Remove(collectionNote);
        await _context.SaveChangesAsync();
        return true;
    }

    public async Task<IEnumerable<CollectionNote>> GetCollectionNotesAsync(Guid collectionId)
    {
        return await _context.CollectionNotes
            .Where(cn => cn.CollectionId == collectionId)
            .Include(cn => cn.Note)
                .ThenInclude(n => n.Creator)
            .OrderByDescending(cn => cn.AddedAt)
            .ToListAsync();
    }
}
