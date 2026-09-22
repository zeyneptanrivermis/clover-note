using System;
using System.ComponentModel.DataAnnotations;

namespace CleanArchitecture.Core.DTOs.QA;

public class QaAnswerDto
{
    public Guid Id { get; set; }
    public Guid PostId { get; set; }
    public Guid UserId { get; set; }
    public string? UserName { get; set; }
    public string? UserAvatarUrl { get; set; }
    public string Content { get; set; } = null!;
    public int VoteCount { get; set; }
    public bool IsAccepted { get; set; }
    public int? CurrentUserVote { get; set; }
    public DateTime Created { get; set; }
    public DateTime? LastModified { get; set; }
}

public class CreateQaAnswerDto
{
    [Required]
    public Guid PostId { get; set; }

    [Required]
    [MaxLength(5000)]
    public string Content { get; set; } = null!;
}

public class UpdateQaAnswerDto
{
    [Required]
    [MaxLength(5000)]
    public string Content { get; set; } = null!;
}

public class VoteQaAnswerDto
{
    /// <summary>
    /// 1 for upvote, -1 for downvote, 0 to revoke vote
    /// </summary>
    [Range(-1, 1)]
    public int VoteValue { get; set; }
}
