using CleanArchitecture.Core.Entities.Auth;

namespace CleanArchitecture.Core.Entities.Profiles;

public class UserInterest
{
    public int UserId { get; set; }

    public int InterestId { get; set; }

    public User User { get; set; } = null!;

    public Interest Interest { get; set; } = null!;
}