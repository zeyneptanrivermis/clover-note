using System;
using System.Collections.Generic;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Notes;
using CleanArchitecture.Core.Entities.Repositories;
using CleanArchitecture.Core.Enums;
using Microsoft.AspNetCore.Http;

namespace CleanArchitecture.Core.DTOs.Notes
{
    public class CreateNoteDto
    {
        public Guid? RepositoryId { get; set; }

        public string Title { get; set; } = null!;

        public string? Description { get; set; }

        public IFormFile File { get; set; } = null!;

        public List<Guid>? TagIds { get; set; }

        public VisibilityType Visibility { get; set; } = VisibilityType.Public;

        public bool IsPaid { get; set; } = false;

        public decimal? Price { get; set; }
    }

    public class NoteCreateResultDto
    {
        public Guid Id { get; set; }
        public string Title { get; set; } = null!;
        public string FileUrl { get; set; } = null!;
    }
}