using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Notes;

public interface INoteInteractionService
{
    Task<Response<object>> ToggleLikeAsync(Guid noteId);
    Task<Response<object>> RecordViewAsync(Guid noteId);
}
