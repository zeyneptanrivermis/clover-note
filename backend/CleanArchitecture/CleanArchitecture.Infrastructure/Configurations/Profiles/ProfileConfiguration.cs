using CleanArchitecture.Core.Entities.Profiles;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Profiles;

public class ProfileConfiguration : IEntityTypeConfiguration<Profile>
{
    public void Configure(EntityTypeBuilder<Profile> builder)
    {
        builder.ToTable("Profiles");

        builder.Property(x => x.Bio)
            .HasMaxLength(500);
            
        builder.Property(x => x.AvatarUrl)
            .HasMaxLength(500);
    }
}
