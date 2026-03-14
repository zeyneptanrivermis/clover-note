using CleanArchitecture.Core.Entities;
using CleanArchitecture.Core.Entities.Profiles;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Profiles;

public class ProfileConfiguration : IEntityTypeConfiguration<UserProfile>
{
    public void Configure(EntityTypeBuilder<UserProfile> builder)
    {
        builder.ToTable("Profiles");

        builder.Property(x => x.Bio)
            .HasMaxLength(500);
            
        builder.Property(x => x.AvatarUrl)
            .HasMaxLength(500);
    }
}
