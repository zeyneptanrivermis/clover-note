using System;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Notes;
using CleanArchitecture.Core.Entities.Notes;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Interfaces.Notes;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;
using System.Linq;
using System.IO;
namespace CleanArchitecture.Infrastructure.Services;

public class NoteService : INoteService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly INoteStorage _noteStorage;
    private readonly IUserContext _userContext;

    public NoteService(
        ApplicationDbContext dbContext,
        INoteStorage noteStorage,
        IUserContext userContext)
    {
        _dbContext = dbContext;
        _noteStorage = noteStorage;
        _userContext = userContext;
    }

    public async Task<Response<object>> CreateNoteAsync(CreateNoteDto dto)
    {
        var userId = _userContext.UserId;

        // 🔹 1. File upload
        var noteId = Guid.NewGuid();
        var extension = Path.GetExtension(dto.File.FileName);
        var blobName = $"{userId}/{noteId}{extension}";

        var fileUrl = await _noteStorage.UploadNoteAsync("notes", dto.File, blobName);

        // 🔹 2. Note oluştur
        var note = new Note
        {
            Id = Guid.NewGuid(),
            RepositoryId = dto.RepositoryId,
            CreatorId = userId,
            Title = dto.Title,
            FileUrl = fileUrl,
            FileType = dto.File.ContentType,
            Visibility = dto.Visibility
        };

        // 🔹 3. Version oluştur
        var version = new NoteVersion
        {
            Id = Guid.NewGuid(),
            NoteId = note.Id,
            CreatorId = userId,
            VersionNumber = 1,
            FileUrl = fileUrl,
            Created = DateTime.UtcNow
        };

        note.Versions.Add(version);

        // 🔹 4. Tag ekle
        if (dto.TagIds != null && dto.TagIds.Any())
        {
            var validTagIds = await _dbContext.Tags
                .Where(t => dto.TagIds.Contains(t.Id))
                .Select(t => t.Id)
                .ToListAsync();

            note.Tags = validTagIds.Select(tagId => new NoteTag
            {
                NoteId = note.Id,
                TagId = tagId
            }).ToList();
        }

        // 🔹 5. Kaydet
        _dbContext.Notes.Add(note);
        await _dbContext.SaveChangesAsync();

        // 🔹 6. Minimal response dön
        var result = new
        {
            note.Id,
            note.Title,
            note.FileUrl
        };

        return new Response<object>(result);
    }
    
}