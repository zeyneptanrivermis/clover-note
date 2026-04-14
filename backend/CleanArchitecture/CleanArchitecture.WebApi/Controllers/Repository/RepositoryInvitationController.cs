// RepositoryInvitationController.cs
using System;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.API.Controllers;

[ApiController]
[Route("api/invitations")]
[Authorize]
public class RepositoryInvitationController : ControllerBase
{
    private readonly IRepositoryInvitationService _invitationService;
    private readonly IUserContext _userContext;

    public RepositoryInvitationController(
        IRepositoryInvitationService invitationService,
        IUserContext userContext)
    {
        _invitationService = invitationService;
        _userContext = userContext;
    }

    // GET api/invitations/my
    [HttpGet("my")]
    public async Task<IActionResult> GetMyInvitations()
    {
        var userId = _userContext.UserId;
        var invitations = await _invitationService.GetUserInvitationsAsync(userId);
        return Ok(invitations);
    }

    // POST api/invitations
    [HttpPost]
    public async Task<IActionResult> InviteUser([FromBody] InviteUserRequest request)
    {
        var invitedBy = _userContext.UserId;

        var result = await _invitationService.InviteUserAsync(
            request.RepositoryId,
            request.InvitedUserName,
            invitedBy,
            request.Role);

        if (!result.Succeeded)
            return BadRequest(result.Message);

        return Ok(new { message = result.Message });
    }

    // PUT api/invitations/{invitationId}/accept
    [HttpPut("{invitationId:guid}/accept")]
    public async Task<IActionResult> AcceptInvitation(Guid invitationId)
    {
        var userId = _userContext.UserId;
        var result = await _invitationService.AcceptInvitationAsync(invitationId, userId);

        if (!result)
            return BadRequest("Davet kabul edilemedi. Davet geçersiz veya süresi dolmuş olabilir.");

        return Ok(new { message = "Davet kabul edildi." });
    }

    // PUT api/invitations/{invitationId}/reject
    [HttpPut("{invitationId:guid}/reject")]
    public async Task<IActionResult> RejectInvitation(Guid invitationId)
    {
        var userId = _userContext.UserId;
        var result = await _invitationService.RejectInvitationAsync(invitationId, userId);

        if (!result)
            return BadRequest("Davet reddedilemedi.");

        return Ok(new { message = "Davet reddedildi." });
    }

    // GET api/invitations/sent
    [HttpGet("sent")]
    public async Task<IActionResult> GetSentInvitations()
    {
        var userId = _userContext.UserId;
        var invitations = await _invitationService.GetSentInvitationsAsync(userId);
        return Ok(invitations);
    }

    // DELETE api/invitations/{invitationId}
    [HttpDelete("{invitationId:guid}")]
    public async Task<IActionResult> RevokeInvitation(Guid invitationId)
    {
        var userId = _userContext.UserId;
        var result = await _invitationService.RevokeInvitationAsync(invitationId, userId);

        if (!result)
            return BadRequest("Davet geri çekilemedi. Davet aktif olmayabilir veya yetkiniz yok.");

        return Ok(new { message = "Davet başarıyla geri çekildi." });
    }
}

public record InviteUserRequest(
    Guid RepositoryId,
    string InvitedUserName,
    RepositoryMemberRole Role);