using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.Wrappers
{
    public class PagedResponse<T> : Response<List<T>>
    {
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
        public int TotalRecords { get; set; }
        public int TotalPages => PageSize > 0 ? (int)Math.Ceiling((double)TotalRecords / PageSize) : 0;
        public bool HasPreviousPage => PageNumber > 1;
        public bool HasNextPage => PageNumber < TotalPages;

        public PagedResponse(List<T> data, int pageNumber, int pageSize, int totalRecords = 0)
        {
            PageNumber = pageNumber;
            PageSize = pageSize;
            TotalRecords = totalRecords > 0 ? totalRecords : (data?.Count ?? 0);
            Data = data ?? new List<T>();
            Succeeded = true;
            Message = null;
            Errors = null;
        }
    }
}
