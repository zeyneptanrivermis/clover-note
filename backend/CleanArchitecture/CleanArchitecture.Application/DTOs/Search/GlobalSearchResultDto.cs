using System.Collections.Generic;
using CleanArchitecture.Core.DTOs.User;
using CleanArchitecture.Core.DTOs.Community;
using CleanArchitecture.Core.DTOs.Notes;

namespace CleanArchitecture.Core.DTOs.Search
{
    public class GlobalSearchResultDto
    {
        public List<UserSearchResultDto> Users { get; set; } = new List<UserSearchResultDto>();
        public List<CommunityDto> Communities { get; set; } = new List<CommunityDto>();
        public List<NoteListDto> Notes { get; set; } = new List<NoteListDto>();
    }
}
