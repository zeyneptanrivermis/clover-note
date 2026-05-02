using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Notes;
using CleanArchitecture.Core.Entities.Notes;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Notes
{   
    public interface INoteService
    {
        Task<Response<object>> CreateNoteAsync(CreateNoteDto dto);
        Task<Response<object>> UpdateNoteAsync(Guid noteId, UpdateNoteDto dto);
        Task<Response<List<NoteListDto>>> GetMyNotesAsync(Guid? repositoryId = null);
        Task<Response<NoteListDto>> OpenNoteByIdAsync(Guid noteId);
        Task<Response<object>> DeleteNoteAsync(Guid noteId);
        Task<Response<object>> ShareNoteAsync(Guid noteId, ShareNoteDto dto);
        Task<Response<object>> ToggleLikeAsync(Guid noteId);
        Task<Response<object>> RecordViewAsync(Guid noteId);
        Task<Response<List<NoteListDto>>> GetUserNotesAsync(Guid targetUserId);
        Task<Response<List<NoteListDto>>> GetLikedNotesAsync();
        Task<Response<List<NoteListDto>>> GetRepositoryNotesAsync(Guid repositoryId);
        Task<Response<List<NoteListDto>>> GetCommunityNotesAsync(Guid communityId);
        Task<PagedResponse<NoteListDto>> SearchNotesAsync(string query, int pageNumber, int pageSize);
    }
}