using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Posts;
using CleanArchitecture.Core.Interfaces.Posts;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.Posts;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class PostsController : ControllerBase
{
    private readonly IPostService _postService;

    public PostsController(IPostService postService)
    {
        _postService = postService;
    }

    // ── CRUD ─────────────────────────────────────────────────────────────────

    /// <summary>
    /// Yeni bir post oluşturur. PostType=Poll ise Poll alanı doldurulmalıdır.
    /// CommunityId null bırakılırsa kişisel post olur.
    /// </summary>
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreatePostDto dto)
    {
        var result = await _postService.CreatePostAsync(dto);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    /// <summary>Mevcut postu günceller (sadece sahip).</summary>
    [HttpPut("{id}")]
    public async Task<IActionResult> Update(Guid id, [FromBody] UpdatePostDto dto)
    {
        var result = await _postService.UpdatePostAsync(id, dto);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    /// <summary>Postu siler (sahip veya community admin/moderatör).</summary>
    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        var result = await _postService.DeletePostAsync(id);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    /// <summary>Tek bir postu döner.</summary>
    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(Guid id)
    {
        var result = await _postService.GetPostByIdAsync(id);
        return result.Succeeded ? Ok(result) : NotFound(result);
    }

    /// <summary>Bir community'nin postlarını sayfalı döner (sabitlenmiş önce).</summary>
    [HttpGet("community/{communityId}")]
    public async Task<IActionResult> GetCommunityPosts(
        Guid communityId,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20)
    {
        return Ok(await _postService.GetCommunityPostsAsync(communityId, page, pageSize));
    }

    /// <summary>Bir kullanıcının kişisel postlarını döner.</summary>
    [HttpGet("user/{userId}")]
    public async Task<IActionResult> GetUserPosts(
        Guid userId,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20)
    {
        return Ok(await _postService.GetUserPostsAsync(userId, page, pageSize));
    }

    // ── LIKES ────────────────────────────────────────────────────────────────

    /// <summary>Beğen / beğeniyi kaldır (toggle).</summary>
    [HttpPost("{id}/like")]
    public async Task<IActionResult> Like(Guid id)
    {
        var result = await _postService.ToggleLikeAsync(id);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    // ── PIN ──────────────────────────────────────────────────────────────────

    /// <summary>Postu sabitle (admin/moderatör).</summary>
    [HttpPut("{id}/pin")]
    public async Task<IActionResult> Pin(Guid id)
    {
        var result = await _postService.PinPostAsync(id);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    /// <summary>Pini kaldır (admin/moderatör).</summary>
    [HttpDelete("{id}/pin")]
    public async Task<IActionResult> Unpin(Guid id)
    {
        var result = await _postService.UnpinPostAsync(id);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    // ── COMMENTS ─────────────────────────────────────────────────────────────

    /// <summary>Posta yorum ekler. ParentCommentId ile reply yapılır.</summary>
    [HttpPost("{id}/comments")]
    public async Task<IActionResult> AddComment(Guid id, [FromBody] CreatePostCommentDto dto)
    {
        var result = await _postService.AddCommentAsync(id, dto);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    /// <summary>Posttaki tüm yorumları (replies dahil) döner.</summary>
    [HttpGet("{id}/comments")]
    public async Task<IActionResult> GetComments(Guid id)
    {
        return Ok(await _postService.GetCommentsAsync(id));
    }

    /// <summary>Yorumu siler.</summary>
    [HttpDelete("comments/{commentId}")]
    public async Task<IActionResult> DeleteComment(Guid commentId)
    {
        var result = await _postService.DeleteCommentAsync(commentId);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    /// <summary>Yorumu beğen / beğeniyi kaldır.</summary>
    [HttpPost("comments/{commentId}/like")]
    public async Task<IActionResult> LikeComment(Guid commentId)
    {
        var result = await _postService.ToggleCommentLikeAsync(commentId);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    // ── POLL ─────────────────────────────────────────────────────────────────

    /// <summary>Görüntülenmeyi kaydeder (günde 1 kez, benzersiz kullanıcı başına).</summary>
    [HttpPost("{id}/view")]
    public async Task<IActionResult> RecordView(Guid id)
    {
        return Ok(await _postService.RecordViewAsync(id));
    }

    /// <summary>
    /// Ankete oy kullanır. Aynı seçeneğe tekrar oy vermek iptal eder (toggle).
    /// IsMultipleChoice=false ise OptionIds tek eleman içermeli.
    /// </summary>
    [HttpPost("{id}/vote")]
    public async Task<IActionResult> Vote(Guid id, [FromBody] VotePollDto dto)
    {
        var result = await _postService.VoteAsync(id, dto);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    /// <summary>Postu topluluk kuralları ihlali nedeniyle şikayet eder.</summary>
    [HttpPost("{id}/report")]
    public async Task<IActionResult> ReportPost(Guid id, [FromBody] CreateReportRequest request)
    {
        var result = await _postService.ReportPostAsync(id, request);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    /// <summary>Yorumu topluluk kuralları ihlali nedeniyle şikayet eder.</summary>
    [HttpPost("comments/{commentId}/report")]
    public async Task<IActionResult> ReportComment(Guid commentId, [FromBody] CreateReportRequest request)
    {
        var result = await _postService.ReportCommentAsync(commentId, request);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }
}
