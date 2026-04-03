

using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Notes;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Notes
{   
    public interface INoteService
    {
        Task<Response<object>> CreateNoteAsync(CreateNoteDto dto);
    }
}