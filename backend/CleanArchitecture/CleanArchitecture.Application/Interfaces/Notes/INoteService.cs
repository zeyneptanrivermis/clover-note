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
        Task<Response<NoteCreateResultDto>> CreateNoteAsync(CreateNoteDto dto);
        Task<Response<NoteCreateResultDto>> UpdateNoteAsync(Guid noteId, UpdateNoteDto dto);
        Task<Response<List<NoteListDto>>> GetMyNotesAsync(Guid? repositoryId = null);
        Task<Response<NoteListDto>> OpenNoteByIdAsync(Guid noteId);
        Task<Response<bool>> DeleteNoteAsync(Guid noteId);
        Task<Response<bool>> ShareNoteAsync(Guid noteId, ShareNoteDto dto);
        Task<Response<bool>> ToggleLikeAsync(Guid noteId);
        Task<Response<bool>> RecordViewAsync(Guid noteId);
        Task<Response<List<NoteListDto>>> GetUserNotesAsync(Guid targetUserId);
        Task<Response<List<NoteListDto>>> GetLikedNotesAsync();
        Task<Response<List<NoteListDto>>> GetRepositoryNotesAsync(Guid repositoryId);
        Task<Response<List<NoteListDto>>> GetCommunityNotesAsync(Guid communityId);
        Task<PagedResponse<NoteListDto>> SearchNotesAsync(string query, int pageNumber, int pageSize);
    }
}