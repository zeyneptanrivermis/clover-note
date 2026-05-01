using CleanArchitecture.Core.Entities.Communities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Communities;

public class CommunityRuleConfiguration : IEntityTypeConfiguration<CommunityRule>
{
    public void Configure(EntityTypeBuilder<CommunityRule> builder)
    {
        builder.ToTable("CommunityRule");

        builder.HasKey(x => x.Id);

        builder.Property(x => x.RuleName)
            .IsRequired()
            .HasMaxLength(60);

        builder.Property(x => x.RuleDescription)
            .IsRequired()
            .HasMaxLength(100);

        builder.Property(x => x.DisplayOrder)
            .IsRequired();
    }
}