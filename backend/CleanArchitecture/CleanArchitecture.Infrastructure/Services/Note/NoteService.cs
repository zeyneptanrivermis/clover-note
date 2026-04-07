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

    public async Task<Response<object>> UpdateNoteAsync(Guid noteId, UpdateNoteDto dto)
    {
        var userId = _userContext.UserId;

        // 🔹 1. Note'u bul, tagler ve versionlar ile birlikte
        var note = await _dbContext.Notes
            .Include(n => n.Tags)
            .Include(n => n.Versions)
            .FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);

        if (note == null)
            return new Response<object>("Note not found");

        if (note.CreatorId != userId)
            return new Response<object>("Unauthorized");

        bool isUpdated = false;

        // 🔹 2. Title ve Visibility güncelle
        if (!string.IsNullOrEmpty(dto.Title) && note.Title != dto.Title)
        {
            note.Title = dto.Title;
            isUpdated = true;
        }

        if (dto.Visibility.HasValue && note.Visibility != dto.Visibility.Value)
        {
            note.Visibility = dto.Visibility.Value;
            isUpdated = true;
        }

        // 🔹 3. Tag güncelleme
        if (dto.TagIds != null)
        {
            var existingTagIds = note.Tags.Select(t => t.TagId).ToList();
            var tagsToRemove = note.Tags.Where(t => !dto.TagIds.Contains(t.TagId)).ToList();
            var tagsToAdd = dto.TagIds.Where(id => !existingTagIds.Contains(id)).ToList();

            if (tagsToRemove.Any())
            {
                _dbContext.RemoveRange(tagsToRemove);
                isUpdated = true;
            }

            if (tagsToAdd.Any())
            {
                var validTagIds = await _dbContext.Tags
                    .Where(t => tagsToAdd.Contains(t.Id))
                    .Select(t => t.Id)
                    .ToListAsync();

                foreach (var tagId in validTagIds)
                {
                    note.Tags.Add(new NoteTag
                    {
                        NoteId = note.Id,
                        TagId = tagId
                    });
                }
                if (validTagIds.Any()) isUpdated = true;
            }
        }

        // 🔹 4. File upload ve yeni version oluştur
        if (dto.File != null)
        {
            var extension = Path.GetExtension(dto.File.FileName);
            var blobName = $"{userId}/{note.Id}_{DateTime.UtcNow.Ticks}{extension}";

            var fileUrl = await _noteStorage.UploadNoteAsync("notes", dto.File, blobName);

            note.FileUrl = fileUrl;
            note.FileType = dto.File.ContentType;

            var maxVersion = note.Versions.Any() ? note.Versions.Max(v => v.VersionNumber) : 0;

            var version = new NoteVersion
            {
                Id = Guid.NewGuid(),
                NoteId = note.Id,
                CreatorId = userId,
                VersionNumber = maxVersion + 1,
                FileUrl = fileUrl,
                Created = DateTime.UtcNow
            };

            note.Versions.Add(version);
            isUpdated = true;
        }

        // 🔹 5. Kaydet
        if (isUpdated)
        {
            _dbContext.Notes.Update(note);
            await _dbContext.SaveChangesAsync();
        }

        // 🔹 6. Minimal response dön
        var result = new
        {
            note.Id,
            note.Title,
            note.FileUrl
        };

        return new Response<object>(result);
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
        var fileUrl = note.FileUrl;
        if (!string.IsNullOrEmpty(fileUrl))
        {
            try
            {
                var uri = new Uri(fileUrl);
                // Extract blob name from URL (everything after /notes/)
                var blobName = uri.AbsolutePath.Substring(uri.AbsolutePath.IndexOf("/notes/") + 7);
                var sasUrl = await _noteStorage.GenerateSasUrlAsync("notes", blobName, System.TimeSpan.FromMinutes(15));
                if (!string.IsNullOrEmpty(sasUrl))
                {
                    fileUrl = sasUrl;
                }
            }
            catch { /* fallback to original url if parsing fails */ }
        }

        var dto = new NoteListDto
        {
            Id = note.Id,
            Title = note.Title,
            FileUrl = fileUrl,
            FileType = note.FileType,
            Visibility = note.Visibility.ToString(),
            RepositoryId = note.RepositoryId,
            RepositoryName = note.Repository?.Name,
            CreatedAt = note.Created,
            Tags = new List<string>()
        };

        return new Response<NoteListDto>(dto);
    }

    public async Task<Response<object>> DeleteNoteAsync(Guid noteId)
    {
        var userId = _userContext.UserId;

        // 🔹 1. Notu bul (soft delete filter bypass'ı gerekmez, silinmemiş olanı buluyoruz zaten)
        var note = await _dbContext.Notes
            .AsTracking()
            .FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);

        if (note == null)
            return new Response<object>("Note not found");

        // 🔐 Sadece sahibi silebilir
        if (note.CreatorId != userId)
            return new Response<object>("Unauthorized");

        // 🔒 Community içinde paylaşılmış mı? (herhangi bir Post'a LinkedNoteId olarak bağlıysa)
        var isLinkedToCommunity = await _dbContext.Posts
            .AnyAsync(p => p.LinkedNoteId == noteId && p.DeletedAt == null);

        if (isLinkedToCommunity)
            return new Response<object>(
                "Bu not bir community içinde paylaşılmış. " +
                "Community silinmeden notu silemezsiniz.");

        // ✅ Güvenli — soft delete uygula
        note.DeletedAt = DateTime.UtcNow;

        _dbContext.Notes.Update(note);
        await _dbContext.SaveChangesAsync();

        return new Response<object>(new { noteId, deleted = true });
    }

    public async Task<(Stream Stream, string ContentType, string FileName)?> StreamNoteFileAsync(Guid noteId)
    {
        var userId = _userContext.UserId;
        var note = await _dbContext.Notes.FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);
        if (note == null || note.CreatorId != userId) return null;

        if (string.IsNullOrEmpty(note.FileUrl)) return null;

        var uri = new Uri(note.FileUrl);
        var blobName = uri.AbsolutePath.Substring(uri.AbsolutePath.IndexOf("/notes/") + 7);

        var (stream, contentType) = await _noteStorage.DownloadAsync("notes", blobName);
        var fileName = Path.GetFileName(blobName);
        return (stream, contentType, fileName);
    }
}