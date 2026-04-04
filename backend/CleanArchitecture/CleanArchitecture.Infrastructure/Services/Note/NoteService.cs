using System;
using System.Collections.Generic;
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

    public async Task<Response<List<NoteListDto>>> GetMyNotesAsync()
    {
        var userId = _userContext.UserId;

        var notes = await _dbContext.Notes
            .Where(n => n.CreatorId == userId && n.DeletedAt == null)
            .Include(n => n.Repository)
            .OrderByDescending(n => n.Created)
            .Select(n => new NoteListDto
            {
                Id = n.Id,
                Title = n.Title,
                FileUrl = n.FileUrl,
                FileType = n.FileType,
                Visibility = n.Visibility.ToString(),
                RepositoryId = n.RepositoryId,
                RepositoryName = n.Repository != null ? n.Repository.Name : null,
                CreatedAt = n.Created
            })
            .ToListAsync();

        return new Response<List<NoteListDto>>(notes);
    }

    public async Task<Response<NoteListDto>> OpenNoteByIdAsync(Guid noteId)
    {
        var userId = _userContext.UserId;

        // 🔹 1. Note çek
        var note = await _dbContext.Notes
            .Include(n => n.Repository)
            .FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);

        if (note == null)
            return new Response<NoteListDto>("Note not found");

        // 🔐 Authorization
        if (note.CreatorId != userId)
            return new Response<NoteListDto>("Unauthorized");

        // 🔹 2. Azure file list
        var prefix = $"{note.CreatorId}/{note.Id}/";

        var files = await _noteStorage.GetNoteFilesAsync("notes", prefix);

        // 🔹 3. fallback (eski sistem)
        if (!files.Any() && !string.IsNullOrEmpty(note.FileUrl))
        {
            files.Add(note.FileUrl);
        }

        // 🔹 4. DTO
        var dto = new NoteListDto
        {
            Id = note.Id,
            Title = note.Title,
            FileUrl = note.FileUrl,
            FileType = note.FileType,
            Visibility = note.Visibility.ToString(),
            RepositoryId = note.RepositoryId,
            RepositoryName = note.Repository?.Name,
            CreatedAt = note.Created,
            Tags = new List<string>()
        };

        return new Response<NoteListDto>(dto);
    }
}