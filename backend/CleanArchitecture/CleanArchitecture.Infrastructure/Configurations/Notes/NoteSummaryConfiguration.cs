using CleanArchitecture.Core.Entities.Notes;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Notes;

public class NoteSummaryConfiguration : IEntityTypeConfiguration<NoteSummary>
{
    public void Configure(EntityTypeBuilder<NoteSummary> builder)
    {
        builder.ToTable("NoteSummaries");

        builder.HasKey(x => x.NoteId);

        builder.HasOne(x => x.Note)
            .WithOne()
            .HasForeignKey<NoteSummary>(x => x.NoteId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
