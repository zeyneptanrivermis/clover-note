using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Posts;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Posts;

public interface IPollService
{
    /// <summary>
    /// Yeni bir anket oluşturur. Post altyapısını otomatik yaratır.
    /// CommunityId null ise kullanıcı anketidir.
    /// </summary>
    Task<Response<PostDto>> CreatePollAsync(CreatePollStandaloneDto dto);

    /// <summary>Poll'u postId üzerinden döner.</summary>
    Task<Response<PostDto>> GetPollByPostIdAsync(Guid postId);

    /// <summary>Bir community'nin anketlerini sayfalı döner.</summary>
    Task<Response<List<PostDto>>> GetCommunityPollsAsync(Guid communityId, int page = 1, int pageSize = 20);

    /// <summary>Kullanıcının kendi anketlerini döner.</summary>
    Task<Response<List<PostDto>>> GetUserPollsAsync(Guid userId, int page = 1, int pageSize = 20);

    /// <summary>Ankete oy kullan / iptal et (toggle).</summary>
    Task<Response<PollDto>> VoteAsync(Guid postId, VotePollDto dto);

    /// <summary>Anketi erken kapat (sadece oluşturan veya admin).</summary>
    Task<Response<object>> ClosePollAsync(Guid postId);

    /// <summary>Anketi sil.</summary>
    Task<Response<object>> DeletePollAsync(Guid postId);
}

/// <summary>Post wrapper'ı olmadan doğrudan anket oluşturmak için DTO.</summary>
public class CreatePollStandaloneDto
{
    public string Title { get; set; } = null!;
    public string? Description { get; set; }
    public Guid? CommunityId { get; set; }
    public string Question { get; set; } = null!;
    public bool IsMultipleChoice { get; set; }
    public DateTime? EndsAt { get; set; }
    public List<string> Options { get; set; } = new();
}
