using CleanArchitecture.Core.Entities.Payments;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Payments;

public class PaidResourceAccessConfiguration : IEntityTypeConfiguration<PaidResourceAccess>
{
    public void Configure(EntityTypeBuilder<PaidResourceAccess> builder)
    {
        builder.ToTable("PaidResourceAccesses");

        builder.HasKey(a => a.Id);

        builder.Property(a => a.ResourceType)
            .IsRequired()
            .HasConversion<string>();   // "Note" / "Repository" olarak sakla

        builder.Property(a => a.Status)
            .IsRequired()
            .HasConversion<string>();   // "Purchased" / "Granted" / "Refunded"

        builder.Property(a => a.ResourceId)
            .IsRequired();

        builder.Property(a => a.GrantedAt)
            .IsRequired();

        builder.Property(a => a.StripeSessionId)
            .HasMaxLength(255);

        builder.Property(a => a.StripePaymentIntentId)
            .HasMaxLength(255);

        builder.Property(a => a.Currency)
            .HasMaxLength(10);

        builder.Property(a => a.StripeCustomerEmail)
            .HasMaxLength(320);         // RFC 5321 max e-mail length

        // ── İlişkiler ────────────────────────────────────────────────────
        builder.HasOne(a => a.User)
            .WithMany()
            .HasForeignKey(a => a.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        // ── İndeksler ────────────────────────────────────────────────────

        // Bir kullanıcı aynı kaynağı yalnızca bir kez satın alabilir / izin alabilir
        builder.HasIndex(a => new { a.UserId, a.ResourceType, a.ResourceId })
            .IsUnique();

        // Webhook idempotency kontrolü için StripeSessionId'ye hızlı erişim
        builder.HasIndex(a => a.StripeSessionId);
    }
}
