//get current user id securely
using System;

namespace CleanArchitecture.Application.Interfaces
{
    public interface IUserContext{
        Guid UserId { get; }
    }
}