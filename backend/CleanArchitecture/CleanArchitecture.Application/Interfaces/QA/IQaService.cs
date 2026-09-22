using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.QA;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.QA;

public interface IQaService
{
    Task<Response<QaAnswerDto>> AddAnswerAsync(CreateQaAnswerDto dto);
    Task<Response<QaAnswerDto>> UpdateAnswerAsync(Guid answerId, UpdateQaAnswerDto dto);
    Task<Response<bool>> DeleteAnswerAsync(Guid answerId);
    Task<Response<List<QaAnswerDto>>> GetAnswersByPostIdAsync(Guid postId);
    Task<Response<int>> VoteAnswerAsync(Guid answerId, int voteValue);
    Task<Response<bool>> AcceptAnswerAsync(Guid answerId);
}
