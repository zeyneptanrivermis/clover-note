using System;
using System.Collections.Generic;
using CleanArchitecture.Core.Enums;
using Microsoft.AspNetCore.Http;

namespace CleanArchitecture.Core.DTOs.Notes
{
    public class UpdateNoteDto
    {
        public string? Title { get; set; }

        public IFormFile? File { get; set; }

        public List<Guid>? TagIds { get; set; }

        public string? Description { get; set; }
        public VisibilityType? Visibility { get; set; }
        public Guid? RepositoryId { get; set; }
        public bool? IsPaid { get; set; }
        public decimal? Price { get; set; }
    }
}
