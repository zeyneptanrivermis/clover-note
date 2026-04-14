using CleanArchitecture.Core.Entities.Notes;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Notes;

public class NotePermissionConfiguration : IEntityTypeConfiguration<NotePermission>
{
    public void Configure(EntityTypeBuilder<NotePermission> builder)
    {
        builder.ToTable("NotePermissions");

        builder.HasKey(np => np.Id);

        builder.HasOne(np => np.Note)
            .WithMany(n => n.Permissions)
            .HasForeignKey(np => np.NoteId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(np => np.InvitedUser)
            .WithMany()
            .HasForeignKey(np => np.InvitedUserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(np => np.InvitedBy)
            .WithMany()
            .HasForeignKey(np => np.InvitedByUserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(np => new { np.NoteId, np.InvitedUserId }).IsUnique();
    }
}
