using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Community;
using CleanArchitecture.Core.Interfaces.Community;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.Community
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class CommunityController : ControllerBase
    {
        private readonly ICommunityService _communityService;

        public CommunityController(ICommunityService communityService)
        {
            _communityService = communityService;
        }
        /// <summary>
        /// Create a Community and become owner.
        /// </summary>
        [HttpPost]
        public async Task<IActionResult> Create([FromBody] CreateCommunityRequest request)
        {
            var result = await _communityService.CreateCommunityAsync(request);
            if (!result.Succeeded)
                return BadRequest(result);
            return Ok(result);
        }
        /// <summary>
        /// List ALL Communitites
        /// </summary>
        [HttpGet]
        public async Task<IActionResult> GetAll()
        {
            var result = await _communityService.GetAllCommunitiesAsync();
            return Ok(result);
        }
        /// <summary>
        /// Get information of a community.
        /// </summary>
        [HttpGet("{id}")]
        public async Task<IActionResult> GetById(Guid id)
        {
            var result = await _communityService.GetCommunityByIdAsync(id);
            if (!result.Succeeded)
                return NotFound(result);
            return Ok(result);
        }
        /// <summary>
        /// Joins a community if it's public.
        /// </summary>
        [HttpPost("{id}/join")]
        public async Task<IActionResult> Join(Guid id)
        {
            var result = await _communityService.JoinCommunityAsync(id);
            if (!result.Succeeded)
                return BadRequest(result);
            return Ok(result);
        }
        
        /// <summary>
        /// Leave a community if you are not the owner.
        /// </summary>
        [HttpPost("{id}/leave")]
        public async Task<IActionResult> Leave(Guid id)
        {
            var result = await _communityService.LeaveCommunityAsync(id);
            if (!result.Succeeded)
                return BadRequest(result);
            return Ok(result);
        }
        
        /// <summary>
        /// Delete a community if you are the owner.
        /// </summary>
        [HttpDelete("{id}")]
        public async Task<IActionResult> Delete(Guid id)
        {
            var result = await _communityService.DeleteCommunityAsync(id);
            if (!result.Succeeded)
                return BadRequest(result);
            return Ok(result);
        }

        /// <summary>
        /// Update community details (owner/admin only).
        /// </summary>
        [HttpPut("{id}")]
        public async Task<IActionResult> Update(Guid id, [FromBody] UpdateCommunityRequest request)
        {
            var result = await _communityService.UpdateCommunityAsync(id, request);
            if (!result.Succeeded)
                return BadRequest(result);
            return Ok(result);
        }

        /// <summary>
        /// Post or update the community story (owner/admin/moderator only). Story expires after 24h automatically.
        /// </summary>
        [HttpPost("{id}/story")]
        public async Task<IActionResult> UpdateStory(Guid id, [FromBody] string storyUrl)
        {
            var result = await _communityService.UpdateCommunityStoryAsync(id, storyUrl);
            if (!result.Succeeded)
                return BadRequest(result);
            return Ok(result);
        }

        /// <summary>
        /// Search communities by name, description or tags.
        /// </summary>
        [HttpGet("search")]
        public async Task<IActionResult> Search([FromQuery] string query, [FromQuery] int pageNumber = 1, [FromQuery] int pageSize = 10)
        {
            var result = await _communityService.SearchCommunitiesAsync(query, pageNumber, pageSize);
            return Ok(result);
        }

        /// <summary>
        /// Upload an image for a community (PP or Banner).
        /// </summary>
        [HttpPost("upload")]
        public async Task<IActionResult> UploadImage(Microsoft.AspNetCore.Http.IFormFile file)
        {
            var result = await _communityService.UploadImageAsync(file);
            if (!result.Succeeded)
            {
                Console.WriteLine($"[CommunityController] Upload failed! Error: {result.Message}");
                return BadRequest(result);
            }
            return Ok(result);
        }

        [HttpGet("{id}/rules")]
        public async Task<IActionResult> GetCommunityRules(Guid id)
        {
            var result = await _communityService.GetCommunityRulesAsync(id);
            
            if (!result.Succeeded)
                return BadRequest(result);
            
            return Ok(result);
            }

        [HttpPut("{id}/rules")]
        public async Task<IActionResult> UpdateCommunityRules(Guid id, [FromBody] UpdateCommunityRulesDto dto)
        {
            var result = await _communityService.UpdateCommunityRulesAsync(id, dto);
            
            if (!result.Succeeded)
                return BadRequest(result);
            
            return Ok(result);
        }
    }
}
