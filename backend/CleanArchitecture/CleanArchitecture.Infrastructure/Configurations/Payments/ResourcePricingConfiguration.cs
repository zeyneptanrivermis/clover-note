using CleanArchitecture.Core.Entities.Payments;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Payments;

public class ResourcePricingConfiguration : IEntityTypeConfiguration<ResourcePricing>
{
    public void Configure(EntityTypeBuilder<ResourcePricing> builder)
    {
        builder.ToTable("ResourcePricings");

        builder.HasKey(p => p.Id);

        builder.Property(p => p.ResourceType)
            .IsRequired()
            .HasConversion<string>();   // "Note" / "Repository"

        builder.Property(p => p.ResourceId)
            .IsRequired();

        builder.Property(p => p.StripePriceId)
            .IsRequired()
            .HasMaxLength(255);

        builder.Property(p => p.StripeProductId)
            .IsRequired()
            .HasMaxLength(255);

        builder.Property(p => p.UnitAmount)
            .IsRequired();

        builder.Property(p => p.Currency)
            .IsRequired()
            .HasMaxLength(10)
            .HasDefaultValue("try");

        builder.Property(p => p.IsActive)
            .IsRequired()
            .HasDefaultValue(true);

        // ── İlişkiler ────────────────────────────────────────────────────
        builder.HasOne(p => p.Owner)
            .WithMany()
            .HasForeignKey(p => p.OwnerId)
            .OnDelete(DeleteBehavior.Cascade);

        // ── İndeks ───────────────────────────────────────────────────────
        // Bir kaynak için yalnızca bir fiyatlandırma olabilir
        builder.HasIndex(p => new { p.ResourceType, p.ResourceId })
            .IsUnique();
    }
}
