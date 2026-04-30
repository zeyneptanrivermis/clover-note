#nullable enable
using CleanArchitecture.Core.Entities.Collections;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace CleanArchitecture.Core.Interfaces;

public interface ICollectionService
{
    Task<IEnumerable<Collection>> GetUserCollectionsAsync(Guid userId);
    Task<Collection?> GetCollectionByIdAsync(Guid collectionId);
    Task<Guid> CreateCollectionAsync(Guid userId, string name, bool isPublic = false);
    Task<bool> DeleteCollectionAsync(Guid userId, Guid collectionId);
    Task<bool> AddNoteToCollectionAsync(Guid userId, Guid collectionId, Guid noteId);
    Task<bool> RemoveNoteFromCollectionAsync(Guid userId, Guid collectionId, Guid noteId);
    Task<IEnumerable<CollectionNote>> GetCollectionNotesAsync(Guid collectionId);
}
