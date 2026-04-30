using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Search;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Interfaces.Community;
using CleanArchitecture.Core.Interfaces.Notes;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.Search
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class SearchController : ControllerBase
    {
        private readonly IUserService _userService;
        private readonly ICommunityService _communityService;
        private readonly INoteService _noteService;

        public SearchController(
            IUserService userService, 
            ICommunityService communityService, 
            INoteService noteService)
        {
            _userService = userService;
            _communityService = communityService;
            _noteService = noteService;
        }

        /// <summary>
        /// Perform a global search across Users, Communities, and Notes.
        /// Returns up to 5 results per category.
        /// </summary>
        [HttpGet("global")]
        public async Task<IActionResult> GlobalSearch([FromQuery] string query)
        {
            if (string.IsNullOrWhiteSpace(query))
            {
                return Ok(new GlobalSearchResultDto());
            }

            int pageSize = 5;
            int pageNumber = 1;

            var usersTask = _userService.SearchUsersAsync(query, pageNumber, pageSize);
            var communitiesTask = _communityService.SearchCommunitiesAsync(query, pageNumber, pageSize);
            var notesTask = _noteService.SearchNotesAsync(query, pageNumber, pageSize);

            await Task.WhenAll(usersTask, communitiesTask, notesTask);

            var result = new GlobalSearchResultDto
            {
                Users = usersTask.Result.Data ?? new System.Collections.Generic.List<CleanArchitecture.Core.DTOs.User.UserSearchResultDto>(),
                Communities = communitiesTask.Result.Data ?? new System.Collections.Generic.List<CleanArchitecture.Core.DTOs.Community.CommunityDto>(),
                Notes = notesTask.Result.Data ?? new System.Collections.Generic.List<CleanArchitecture.Core.DTOs.Notes.NoteListDto>()
            };

            return Ok(result);
        }
    }
}
