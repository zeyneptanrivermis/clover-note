using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Notes;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Notes;

public interface INoteSharingService
{
    Task<Response<object>> ShareNoteAsync(Guid noteId, ShareNoteDto dto);
}
