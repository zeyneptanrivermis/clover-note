using CleanArchitecture.Core.Entities.Interactions;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Interactions;

public class NoteDailyStatConfiguration : IEntityTypeConfiguration<NoteDailyStat>
{
    public void Configure(EntityTypeBuilder<NoteDailyStat> builder)
    {
        builder.ToTable("NoteDailyStats");

        builder.HasKey(x => new { x.NoteId, x.StatDate });
    }
}
