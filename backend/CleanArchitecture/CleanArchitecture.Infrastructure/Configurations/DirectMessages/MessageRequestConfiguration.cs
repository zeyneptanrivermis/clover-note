using CleanArchitecture.Core.Entities.DirectMessages;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.DirectMessages;

public class MessageRequestConfiguration : IEntityTypeConfiguration<MessageRequest>
{
    public void Configure(EntityTypeBuilder<MessageRequest> builder)
    {
        builder.ToTable("MessageRequests");

        builder.HasKey(x => x.Id);

        builder.HasIndex(x => x.RecipientId);
        builder.HasIndex(x => new { x.SenderId, x.RecipientId }).IsUnique();

        builder
            .HasOne(x => x.Sender)
            .WithMany()
            .HasForeignKey(x => x.SenderId)
            .OnDelete(DeleteBehavior.Restrict);

        builder
            .HasOne(x => x.Recipient)
            .WithMany()
            .HasForeignKey(x => x.RecipientId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
