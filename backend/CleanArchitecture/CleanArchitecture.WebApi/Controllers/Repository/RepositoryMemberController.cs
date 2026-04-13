// RepositoryMemberController.cs
using System;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Repositories;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.API.Controllers;

[ApiController]
[Route("api/repositories/{repositoryId:guid}/members")]
[Authorize]
public class RepositoryMemberController : ControllerBase
{
    private readonly IRepositoryMemberService _memberService;
    private readonly IUserContext _userContext;

    public RepositoryMemberController(
        IRepositoryMemberService memberService,
        IUserContext userContext)
    {
        _memberService = memberService;
        _userContext = userContext;
    }

    // GET api/repositories/{repositoryId}/members
    [HttpGet]
    public async Task<IActionResult> GetMembers(Guid repositoryId)
    {
        var members = await _memberService.GetRepositoryMembersAsync(repositoryId);
        
        var dtos = members.Select(m => new RepositoryMemberDto
        {
            UserId = m.UserId,
            UserName = m.User.Name, // UserName AppUser'da yok, Name'i kullanıyoruz.
            FullName = $"{m.User.Name} {m.User.Surname}",
            Email = "", // Email AppUser'da yok, gerekirse Identity'den çekilmeli.
            AvatarUrl = m.User.Profile?.AvatarUrl,
            RepositoryId = m.RepositoryId,
            RepositoryName = m.Repository.Name,
            Role = m.Role,
            JoinedAt = m.JoinedAt
        });

        return Ok(dtos);
    }

    // PUT api/repositories/{repositoryId}/members/{userId}/role
    [HttpPut("{userId:guid}/role")]
    public async Task<IActionResult> ChangeRole(
        Guid repositoryId,
        Guid userId,
        [FromBody] ChangeRoleRequest request)
    {
        var result = await _memberService.ChangeMemberRoleAsync(repositoryId, userId, request.NewRole);

        if (!result)
            return BadRequest("Rol değiştirilemedi. Yetkiniz olmayabilir veya hedef kullanıcı Owner olabilir.");

        return Ok(new { message = "Rol başarıyla güncellendi." });
    }

    // DELETE api/repositories/{repositoryId}/members/{userId}
    [HttpDelete("{userId:guid}")]
    public async Task<IActionResult> RemoveMember(Guid repositoryId, Guid userId)
    {
        var result = await _memberService.RemoveMemberAsync(repositoryId, userId);

        if (!result)
            return BadRequest("Üye kaldırılamadı. Yetkiniz olmayabilir veya kullanıcı Owner olabilir.");

        return Ok(new { message = "Üye başarıyla kaldırıldı." });
    }

    // DELETE api/repositories/{repositoryId}/members/leave
    [HttpDelete("leave")]
    public async Task<IActionResult> LeaveRepository(Guid repositoryId)
    {
        var userId = _userContext.UserId;
        var result = await _memberService.LeaveRepositoryAsync(repositoryId, userId);

        if (!result)
            return BadRequest("Repodan ayrılamadınız. Owner kullanıcılar ayrılamaz.");

        return Ok(new { message = "Repodan başarıyla ayrıldınız." });
    }
}

public record ChangeRoleRequest(RepositoryMemberRole NewRole);