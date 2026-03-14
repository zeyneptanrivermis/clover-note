using System;

namespace CleanArchitecture.Core.Entities.Interactions;

public class NoteDailyStat
{
    public Guid NoteId { get; set; }

    public DateOnly StatDate { get; set; }

    public int ViewCount { get; set; }

    public int LikeCount { get; set; }

    public int CommentCount { get; set; }

    public int SaveCount { get; set; }

    public int ShareCount { get; set; }
}
