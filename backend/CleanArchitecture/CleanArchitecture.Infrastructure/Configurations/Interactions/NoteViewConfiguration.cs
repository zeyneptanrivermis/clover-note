using CleanArchitecture.Core.Entities.Interactions;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Interactions;

public class NoteViewConfiguration : IEntityTypeConfiguration<NoteView>
{
    public void Configure(EntityTypeBuilder<NoteView> builder)
    {
        builder.ToTable("NoteViews");

        builder
            .HasOne(x => x.Note)
            .WithMany(n => n.Views)
            .HasForeignKey(x => x.NoteId);

        builder.HasIndex(x => x.NoteId);
        builder.HasIndex(x => x.UserId);
    }
}
