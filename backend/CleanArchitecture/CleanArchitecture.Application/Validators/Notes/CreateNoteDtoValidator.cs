using CleanArchitecture.Core.DTOs.Notes;
using FluentValidation;

namespace CleanArchitecture.Core.Validators.Notes
{
    public class CreateNoteDtoValidator : AbstractValidator<CreateNoteDto>
    {
        public CreateNoteDtoValidator()
        {
            RuleFor(x => x.Title)
                .NotEmpty().WithMessage("Not başlığı zorunludur.")
                .MaximumLength(200).WithMessage("Not başlığı en fazla 200 karakter olabilir.");

            RuleFor(x => x.File)
                .NotNull().WithMessage("Yüklenecek dosya seçilmelidir.");

            When(x => x.IsPaid, () =>
            {
                RuleFor(x => x.Price)
                    .NotNull().WithMessage("Ücretli notlar için fiyat belirtilmelidir.")
                    .GreaterThan(0).WithMessage("Fiyat 0'dan büyük olmalıdır.");
            });
        }
    }
}
