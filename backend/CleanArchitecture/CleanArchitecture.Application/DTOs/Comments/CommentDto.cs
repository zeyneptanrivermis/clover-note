using System;

namespace CleanArchitecture.Core.DTOs.Comments
{
    public class CommentDto
    {
        public Guid Id { get; set; }
        public Guid NoteId { get; set; }
        public Guid UserId { get; set; }
        public string UserName { get; set; } = null!;
        public string? UserAvatarUrl { get; set; }
        public string Content { get; set; } = null!;
        public DateTime Created { get; set; }
        public Guid? ParentCommentId { get; set; }
    }

    public class CreateCommentDto
    {
        public string Content { get; set; } = null!;
        public Guid? ParentCommentId { get; set; }
    }
}
