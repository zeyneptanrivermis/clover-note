using CleanArchitecture.Core.Entities.Social;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Social;

public class UserBadgeConfiguration : IEntityTypeConfiguration<UserBadge>
{
    public void Configure(EntityTypeBuilder<UserBadge> builder)
    {
        builder.ToTable("UserBadges");

        builder.HasKey(x => x.Id);

        builder.HasIndex(x => new { x.UserId, x.BadgeId }).IsUnique(false);
        builder.HasIndex(x => new { x.UserId, x.SystemBadge }).IsUnique(false);

        builder.Property(x => x.SystemBadge)
            .HasConversion<int?>()
            .IsRequired(false);

        builder.Property(x => x.AwardedAt)
            .IsRequired();

        builder.HasOne(x => x.User)
            .WithMany(x => x.UserBadges)
            .HasForeignKey(x => x.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(x => x.Badge)
            .WithMany(x => x.UserBadges)
            .HasForeignKey(x => x.BadgeId)
            .IsRequired(false)
            .OnDelete(DeleteBehavior.Restrict);
    }
}