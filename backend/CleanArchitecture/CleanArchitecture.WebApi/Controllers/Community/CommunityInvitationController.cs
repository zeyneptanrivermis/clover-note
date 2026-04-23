using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Community;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.Community
{
    [ApiController]
    [Route("api/community")]
    [Authorize]
    public class CommunityInvitationController : ControllerBase
    {
        private readonly ICommunityInvitationService _invitationService;

        public CommunityInvitationController(ICommunityInvitationService invitationService)
        {
            _invitationService = invitationService;
        }

        /// <summary>
        /// Invite a user to a community.
        /// </summary>
        [HttpPost("{communityId}/invite/{userId}")]
        public async Task<IActionResult> Invite(Guid communityId, Guid userId, [FromQuery] CommunityMemberRole role = CommunityMemberRole.Member)
        {
            var result = await _invitationService.InviteUserAsync(communityId, userId, role);
            if (!result.Succeeded) return BadRequest(result);
            return Ok(result);
        }

        /// <summary>
        /// Accept an invitation to join a community.
        /// </summary>
        [HttpPost("invitations/{invitationId}/accept")]
        public async Task<IActionResult> Accept(Guid invitationId)
        {
            var result = await _invitationService.AcceptInvitationAsync(invitationId);
            if (!result.Succeeded) return BadRequest(result);
            return Ok(result);
        }

        /// <summary>
        /// Decline an invitation to join a community.
        /// </summary>
        [HttpPost("invitations/{invitationId}/decline")]
        public async Task<IActionResult> Decline(Guid invitationId)
        {
            var result = await _invitationService.DeclineInvitationAsync(invitationId);
            if (!result.Succeeded) return BadRequest(result);
            return Ok(result);
        }

        /// <summary>
        /// Get current user's pending invitations.
        /// </summary>
        [HttpGet("invitations/my")]
        public async Task<IActionResult> GetMyInvitations()
        {
            var result = await _invitationService.GetUserInvitationsAsync();
            return Ok(result);
        }

        /// <summary>
        /// Cancel a sent invitation.
        /// </summary>
        [HttpDelete("invitations/{invitationId}")]
        public async Task<IActionResult> CancelInvitation(Guid invitationId)
        {
            var result = await _invitationService.CancelInvitationAsync(invitationId);
            if (!result.Succeeded) return BadRequest(result);
            return Ok(result);
        }
    }
}
