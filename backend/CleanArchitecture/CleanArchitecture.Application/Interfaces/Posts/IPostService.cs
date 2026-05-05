using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Posts;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Posts;

public interface IPostService
{
    // ── Posts ────────────────────────────────────────────────────────────────

    /// <summary>Yeni bir post (Standard veya Poll) oluşturur.</summary>
    Task<Response<PostDto>> CreatePostAsync(CreatePostDto dto);

    /// <summary>Post başlığını/içeriğini günceller. Sadece sahibi yapabilir.</summary>
    Task<Response<PostDto>> UpdatePostAsync(Guid postId, UpdatePostDto dto);

    /// <summary>Postu soft-delete ile siler. Sahibi veya community admin yapabilir.</summary>
    Task<Response<object>> DeletePostAsync(Guid postId);

    /// <summary>Tek bir postu detaylarıyla döner.</summary>
    Task<Response<PostDto>> GetPostByIdAsync(Guid postId);

    /// <summary>Bir community'nin postlarını sayfalı döner (en yeni önce).</summary>
    Task<Response<List<PostDto>>> GetCommunityPostsAsync(Guid communityId, int page = 1, int pageSize = 20);

    /// <summary>Kullanıcının kişisel postlarını döner.</summary>
    Task<Response<List<PostDto>>> GetUserPostsAsync(Guid userId, int page = 1, int pageSize = 20);

    /// <summary>Post beğeni toggle (beğen / beğeniyi kaldır).</summary>
    Task<Response<object>> ToggleLikeAsync(Guid postId);

    /// <summary>Postu sabitle (community admin).</summary>
    Task<Response<object>> PinPostAsync(Guid postId);

    /// <summary>Pinin kaldırılması (community admin).</summary>
    Task<Response<object>> UnpinPostAsync(Guid postId);

    // ── Comments ─────────────────────────────────────────────────────────────

    /// <summary>Posta yorum ekler. ParentCommentId varsa reply olur.</summary>
    Task<Response<PostCommentDto>> AddCommentAsync(Guid postId, CreatePostCommentDto dto);

    /// <summary>Yorumu siler (sahibi veya community admin).</summary>
    Task<Response<object>> DeleteCommentAsync(Guid commentId);

    /// <summary>Posttaki yorumları (top-level) replies ile birlikte döner.</summary>
    Task<Response<List<PostCommentDto>>> GetCommentsAsync(Guid postId);

    /// <summary>Yorum beğeni toggle.</summary>
    Task<Response<object>> ToggleCommentLikeAsync(Guid commentId);

    // ── Polls ─────────────────────────────────────────────────────────────────

    /// <summary>Ankette oy kullanır. İptal etmek için aynı seçeneğe tekrar oy ver.</summary>
    Task<Response<PollDto>> VoteAsync(Guid postId, VotePollDto dto);

    /// <summary>Görüntülenmeyi kaydeder (günde 1 kez, benzersiz kullanıcı başına).</summary>
    Task<Response<object>> RecordViewAsync(Guid postId);

}
