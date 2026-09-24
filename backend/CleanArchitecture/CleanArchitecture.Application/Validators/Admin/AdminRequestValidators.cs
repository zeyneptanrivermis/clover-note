using CleanArchitecture.Core.DTOs.Admin;
using FluentValidation;

namespace CleanArchitecture.Core.Validators.Admin
{
    public class UpdateUserRolesRequestValidator : AbstractValidator<UpdateUserRolesRequest>
    {
        public UpdateUserRolesRequestValidator()
        {
            RuleFor(x => x.Roles)
                .NotNull().WithMessage("Rol listesi zorunludur.")
                .Must(roles => roles != null && roles.Count > 0)
                .WithMessage("En az bir rol atanmalıdır.");
        }
    }

    public class ToggleUserLockoutRequestValidator : AbstractValidator<ToggleUserLockoutRequest>
    {
        public ToggleUserLockoutRequestValidator()
        {
            When(x => x.Lockout && x.LockoutDays.HasValue, () =>
            {
                RuleFor(x => x.LockoutDays!.Value)
                    .GreaterThan(0)
                    .WithMessage("Askıya alma gün sayısı pozitif bir sayı olmalıdır.");
            });

            RuleFor(x => x.Reason)
                .MaximumLength(500)
                .WithMessage("Askıya alma gerekçesi en fazla 500 karakter olabilir.");
        }
    }

    public class ResolveReportRequestValidator : AbstractValidator<ResolveReportRequest>
    {
        public ResolveReportRequestValidator()
        {
            RuleFor(x => x.ActionNotes)
                .MaximumLength(1000)
                .WithMessage("İşlem notu en fazla 1000 karakter olabilir.");
        }
    }
}
