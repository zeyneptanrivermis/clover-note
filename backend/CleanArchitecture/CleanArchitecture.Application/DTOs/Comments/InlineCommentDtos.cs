using System;
using System.ComponentModel.DataAnnotations;

namespace CleanArchitecture.Core.DTOs.Comments;

public class InlineCommentDto
{
    public Guid Id { get; set; }
    public Guid NoteId { get; set; }
    public Guid UserId { get; set; }
    public string? UserName { get; set; }
    public string? UserAvatarUrl { get; set; }
    public int LineNumber { get; set; }
    public int OffsetStart { get; set; }
    public int OffsetEnd { get; set; }
    public string Content { get; set; } = null!;
    public bool IsResolved { get; set; }
    public DateTime Created { get; set; }
    public DateTime? LastModified { get; set; }
}

public class CreateInlineCommentDto
{
    [Required]
    public Guid NoteId { get; set; }

    [Range(1, int.MaxValue)]
    public int LineNumber { get; set; }

    [Range(0, int.MaxValue)]
    public int OffsetStart { get; set; }

    [Range(0, int.MaxValue)]
    public int OffsetEnd { get; set; }

    [Required]
    [MaxLength(2000)]
    public string Content { get; set; } = null!;
}

public class UpdateInlineCommentDto
{
    [MaxLength(2000)]
    public string? Content { get; set; }

    public bool? IsResolved { get; set; }
}
