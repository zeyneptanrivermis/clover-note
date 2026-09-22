using CleanArchitecture.Core.Entities.Auth;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Auth;

public class EmailVerificationCodeConfiguration : IEntityTypeConfiguration<EmailVerificationCode>
{
    public void Configure(EntityTypeBuilder<EmailVerificationCode> builder)
    {
        builder.ToTable("EmailVerificationCodes");

        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).HasDefaultValueSql("uuid_generate_v1mc()");

        builder.Property(x => x.UserId)
            .IsRequired()
            .HasMaxLength(450); // AspNetUsers Id max length

        builder.Property(x => x.Code)
            .IsRequired()
            .HasMaxLength(6);

        builder.Property(x => x.ExpiresAt).IsRequired();
        builder.Property(x => x.IsUsed).HasDefaultValue(false);
        builder.Property(x => x.CreatedAt).IsRequired();

        // Geçerli kodları hızlı bulmak için index
        builder.HasIndex(x => new { x.UserId, x.Code });
    }
}
