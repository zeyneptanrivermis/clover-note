using System;
using System.Threading.Tasks;
using System.Collections.Generic;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Core.Entities.Interactions;

namespace CleanArchitecture.Core.Interfaces.Notes{
    public interface INoteBookmarkService
    {
        Task<bool> BookmarkNoteAsync(Guid userId, Guid noteId);
        Task<bool> RemoveBookmarkAsync(Guid userId, Guid noteId);
        Task<bool> IsBookmarkedAsync(Guid userId, Guid noteId);
        Task<IEnumerable<NoteBookmark>> GetUserBookmarksAsync(Guid userId, int page = 1, int pageSize = 20);
        Task<int> GetBookmarkCountAsync(Guid noteId);
    }
}

