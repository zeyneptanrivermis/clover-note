using CleanArchitecture.Core.DTOs.Posts;
using CleanArchitecture.Core.Enums;
using FluentValidation;

namespace CleanArchitecture.Core.Validators.Posts
{
    public class CreatePostDtoValidator : AbstractValidator<CreatePostDto>
    {
        public CreatePostDtoValidator()
        {
            RuleFor(x => x.Title)
                .NotEmpty().WithMessage("Post başlığı zorunludur.")
                .MaximumLength(250).WithMessage("Post başlığı en fazla 250 karakter olabilir.");

            When(x => x.PostType == PostType.Standard, () =>
            {
                RuleFor(x => x.Content)
                    .NotEmpty().WithMessage("Standart postlar için içerik zorunludur.");
            });

            When(x => x.PostType == PostType.Poll, () =>
            {
                RuleFor(x => x.Poll)
                    .NotNull().WithMessage("Anket bilgileri zorunludur.");

                RuleFor(x => x.Poll!.Question)
                    .NotEmpty().WithMessage("Anket sorusu zorunludur.")
                    .When(x => x.Poll != null);

                RuleFor(x => x.Poll!.Options)
                    .NotNull().WithMessage("Anket seçenekleri zorunludur.")
                    .Must(options => options != null && options.Count >= 2)
                    .WithMessage("Anket için en az 2 seçenek gereklidir.")
                    .When(x => x.Poll != null);
            });
        }
    }

    public class CreateReportRequestValidator : AbstractValidator<CreateReportRequest>
    {
        public CreateReportRequestValidator()
        {
            RuleFor(x => x.Reason)
                .NotEmpty().WithMessage("Şikayet gerekçesi zorunludur.")
                .MaximumLength(500).WithMessage("Şikayet gerekçesi en fazla 500 karakter olabilir.");
        }
    }
}
