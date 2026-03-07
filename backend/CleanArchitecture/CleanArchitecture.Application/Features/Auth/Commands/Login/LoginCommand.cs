using CleanArchitecture.Core.DTOs.Account;
using MediatR;

namespace CleanArchitecture.Application.Features.Auth.Commands.Login;

public class LoginCommand : IRequest<AuthenticationResponse>
{
    public string Email { get; set; } = null!;
    public string Password { get; set; } = null!;
}