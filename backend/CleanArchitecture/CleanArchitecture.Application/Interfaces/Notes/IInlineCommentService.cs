using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Comments;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Notes;

public interface IInlineCommentService
{
    Task<Response<InlineCommentDto>> AddInlineCommentAsync(CreateInlineCommentDto dto);
    Task<Response<InlineCommentDto>> UpdateInlineCommentAsync(Guid commentId, UpdateInlineCommentDto dto);
    Task<Response<bool>> DeleteInlineCommentAsync(Guid commentId);
    Task<Response<bool>> ResolveInlineCommentAsync(Guid commentId);
    Task<Response<List<InlineCommentDto>>> GetInlineCommentsByNoteIdAsync(Guid noteId, int? lineNumber);
}
