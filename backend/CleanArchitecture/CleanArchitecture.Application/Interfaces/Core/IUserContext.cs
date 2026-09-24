using System;

namespace CleanArchitecture.Application.Interfaces
{
    public interface IUserContext
    {
        Guid UserId { get; }
        string? IdentityId { get; }
    }
}