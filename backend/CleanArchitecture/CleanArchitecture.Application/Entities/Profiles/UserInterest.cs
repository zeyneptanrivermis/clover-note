using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Profiles;

public class UserInterest
{
    public Guid UserId { get; set; }

    public Interests Interest { get; set; }

    public User User { get; set; } = null!;

}