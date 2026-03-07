using FluentValidation;
using CleanArchitecture.Application.Features.Auth.Commands.Register;

namespace CleanArchitecture.Application.Features.Auth.Commands.Register;

public class RegisterCommandValidator : AbstractValidator<RegisterCommand>
{
    public RegisterCommandValidator()
    {
        RuleFor(x => x.FirstName)
            .NotEmpty().WithMessage("İsim alanı boş olamaz.");

        RuleFor(x => x.LastName)
            .NotEmpty().WithMessage("Soyisim alanı boş olamaz.");

        RuleFor(x => x.UserName)
            .NotEmpty().WithMessage("Username boş olamaz.")
            .MinimumLength(3).WithMessage("Kullanıcı alanı en az 3 karakter olmalıdır.");

        RuleFor(x => x.Email)
            .NotEmpty().WithMessage("Email boş olamaz.")
            .EmailAddress().WithMessage("Geçerli bir email giriniz.");

        RuleFor(x => x.Password)
            .NotEmpty().WithMessage("Şifre boş olamaz.")
            .MinimumLength(6).WithMessage("Şifre en az 6 karakter olmalıdır.");
    }
}