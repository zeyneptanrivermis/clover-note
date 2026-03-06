using MediatR;
using System.Threading;
using System.Threading.Tasks;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.DTOs.Account;

namespace CleanArchitecture.Application.Features.Auth.Commands.Login;

public class LoginCommandHandler : IRequestHandler<LoginCommand, AuthenticationResponse>
{
    private readonly IAccountService _accountService;

    public LoginCommandHandler(IAccountService accountService)
    {
        _accountService = accountService;
    }

    public async Task<AuthenticationResponse> Handle(LoginCommand request, CancellationToken cancellationToken)
    {
        return await _accountService.AuthenticateAsync(
            new AuthenticationRequest
            {
                Email = request.Email,
                Password = request.Password
            },
            "0.0.0.0"
        );
    }
}