using CleanArchitecture.Core.Entities.Interactions;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Interactions;

public class NoteLikeConfiguration : IEntityTypeConfiguration<NoteLike>
{
    public void Configure(EntityTypeBuilder<NoteLike> builder)
    {
        builder.ToTable("NoteLikes");

        builder.HasKey(x => new { x.UserId, x.NoteId });

        builder
            .HasOne(x => x.User)
            .WithMany()
            .HasForeignKey(x => x.UserId);

        builder
            .HasOne(x => x.Note)
            .WithMany(n => n.Likes)
            .HasForeignKey(x => x.NoteId);
    }
}
