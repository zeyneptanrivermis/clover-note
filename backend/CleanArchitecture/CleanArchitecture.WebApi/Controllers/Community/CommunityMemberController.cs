using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Community;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.Community
{
    [ApiController]
    [Route("api/community/{communityId}/members")]
    [Authorize]
    public class CommunityMemberController : ControllerBase
    {
        private readonly ICommunityMemberService _memberService;

        public CommunityMemberController(ICommunityMemberService memberService)
        {
            _memberService = memberService;
        }

        [HttpGet]
        public async Task<IActionResult> GetMembers(Guid communityId)
        {
            var result = await _memberService.GetCommunityMembersAsync(communityId);
            return Ok(result);
        }

        [HttpPut("{userId}/role")]
        public async Task<IActionResult> ChangeRole(Guid communityId, Guid userId, [FromQuery] CommunityMemberRole role)
        {
            var result = await _memberService.ChangeMemberRoleAsync(communityId, userId, role);
            if (!result.Succeeded) return BadRequest(result);
            return Ok(result);
        }

        [HttpDelete("{userId}")]
        public async Task<IActionResult> RemoveMember(Guid communityId, Guid userId)
        {
            var result = await _memberService.RemoveMemberAsync(communityId, userId);
            if (!result.Succeeded) return BadRequest(result);
            return Ok(result);
        }

        [HttpPost("{userId}/ban")]
        public async Task<IActionResult> BanMember(Guid communityId, Guid userId, [FromBody] string reason)
        {
            var result = await _memberService.BanMemberAsync(communityId, userId, reason);
            if (!result.Succeeded) return BadRequest(result);
            return Ok(result);
        }

        [HttpPost("{userId}/unban")]
        public async Task<IActionResult> UnbanMember(Guid communityId, Guid userId)
        {
            var result = await _memberService.UnbanMemberAsync(communityId, userId);
            if (!result.Succeeded) return BadRequest(result);
            return Ok(result);
        }
    }
}
