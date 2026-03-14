using CleanArchitecture.Core.Entities;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Profiles;
using CleanArchitecture.Core.Entities.Social;
using CleanArchitecture.Core.Entities.Repositories;
using CleanArchitecture.Core.Entities.Notes;
using CleanArchitecture.Core.Entities.Collections;
using CleanArchitecture.Core.Entities.Comments;
using CleanArchitecture.Core.Entities.Communities;
using CleanArchitecture.Core.Entities.Posts;
using CleanArchitecture.Core.Entities.Polls;
using CleanArchitecture.Core.Entities.QA;
using CleanArchitecture.Core.Entities.Calendar;
using CleanArchitecture.Core.Entities.Notifications;
using CleanArchitecture.Core.Entities.Interactions;
using CleanArchitecture.Core.Interfaces;
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using CleanArchitecture.Infrastructure.Models;
using System;


namespace CleanArchitecture.Infrastructure.Contexts;

public class ApplicationDbContext : IdentityDbContext<ApplicationUser>
{
    private readonly IDateTimeService _dateTime;
    private readonly IAuthenticatedUserService _authenticatedUser;

    public ApplicationDbContext(
        DbContextOptions<ApplicationDbContext> options,
        IDateTimeService dateTime,
        IAuthenticatedUserService authenticatedUser
    ) : base(options)
    {
        ChangeTracker.QueryTrackingBehavior = QueryTrackingBehavior.NoTracking;

        _dateTime = dateTime;
        _authenticatedUser = authenticatedUser;
    }

    // AUTH
    public DbSet<User> Users => Set<User>();
    public DbSet<RefreshToken> RefreshTokens => Set<RefreshToken>();
    public DbSet<PushToken> PushTokens => Set<PushToken>();
    public DbSet<UserNotificationSettings> UserNotificationSettings => Set<UserNotificationSettings>();

    // PROFILE
    public DbSet<UserProfile> Profiles => Set<UserProfile>();
    public DbSet<Interest> Interests => Set<Interest>();
    public DbSet<UserInterest> UserInterests => Set<UserInterest>();

    // SOCIAL
    public DbSet<Follow> Follows => Set<Follow>();
    public DbSet<UserBlock> UserBlocks => Set<UserBlock>();
    public DbSet<Badge> Badges => Set<Badge>();
    public DbSet<UserBadge> UserBadge => Set<UserBadge>();

    // REPOSITORIES
    public DbSet<Repository> Repositories => Set<Repository>();
    public DbSet<RepositoryMember> RepositoryMembers => Set<RepositoryMember>();
    public DbSet<RepositoryInvitation> RepositoryInvitations => Set<RepositoryInvitation>();

    // NOTES
    public DbSet<Note> Notes => Set<Note>();
    public DbSet<NoteVersion> NoteVersions => Set<NoteVersion>();
    public DbSet<NoteEmbedding> NoteEmbeddings => Set<NoteEmbedding>();
    public DbSet<NoteSummary> NoteSummaries => Set<NoteSummary>();

    // TAGS
    public DbSet<Tag> Tags => Set<Tag>();
    public DbSet<NoteTag> NoteTags => Set<NoteTag>();

    // COLLECTIONS
    public DbSet<Collection> Collections => Set<Collection>();
    public DbSet<CollectionNote> CollectionNotes => Set<CollectionNote>();
    public DbSet<UserPinnedNote> UserPinnedNotes => Set<UserPinnedNote>();

    // COMMENTS
    public DbSet<Comment> Comments => Set<Comment>();
    public DbSet<CommentReport> CommentReports => Set<CommentReport>();
    public DbSet<InlineComment> InlineComments => Set<InlineComment>();
    public DbSet<NoteLike> NoteLikes => Set<NoteLike>();
    public DbSet<CommentLike> CommentLikes => Set<CommentLike>();
    public DbSet<NoteView> NoteViews => Set<NoteView>();
    public DbSet<NoteDailyStat> NoteDailyStats => Set<NoteDailyStat>();

    // COMMUNITIES
    public DbSet<Community> Communities => Set<Community>();
    public DbSet<CommunityMember> CommunityMembers => Set<CommunityMember>();
    public DbSet<CommunityTag> CommunityTags => Set<CommunityTag>();
    public DbSet<CommunityInvitation> CommunityInvitations => Set<CommunityInvitation>();
    public DbSet<CommunityJoinRequest> CommunityJoinRequests => Set<CommunityJoinRequest>();

    // POSTS
    public DbSet<Post> Posts => Set<Post>();
    public DbSet<PostLike> PostLikes => Set<PostLike>();
    public DbSet<PostComment> PostComments => Set<PostComment>();
    public DbSet<PostCommentLike> PostCommentLikes => Set<PostCommentLike>();
    public DbSet<PostReport> PostReports => Set<PostReport>();

    // POLLS
    public DbSet<Poll> Polls => Set<Poll>();
    public DbSet<PollOption> PollOptions => Set<PollOption>();
    public DbSet<PollVote> PollVotes => Set<PollVote>();

    // QA
    public DbSet<QaAnswer> QaAnswers => Set<QaAnswer>();
    public DbSet<QaAnswerVote> QaAnswerVotes => Set<QaAnswerVote>();

    // CALENDAR
    public DbSet<CalendarEvent> CalendarEvents => Set<CalendarEvent>();
    public DbSet<CalendarReminder> CalendarReminders => Set<CalendarReminder>();

    // NOTIFICATIONS
    public DbSet<Notification> Notifications => Set<Notification>();


    public override async Task<int> SaveChangesAsync(CancellationToken cancellationToken = default){
    foreach (var entry in ChangeTracker.Entries<AuditableEntity>())
    {
        if (entry.State == EntityState.Added)
        {
            entry.Entity.CreatedBy = "system";
            entry.Entity.Created = DateTime.UtcNow;
        }
        if (entry.State == EntityState.Modified)
        {
            entry.Entity.LastModifiedBy = "system";
            entry.Entity.LastModified = DateTime.UtcNow;
        }
    }
    return await base.SaveChangesAsync(cancellationToken);
}

    protected override void OnModelCreating(ModelBuilder builder)
    {
        base.OnModelCreating(builder);

        // Load all Fluent Configurations automatically
        builder.ApplyConfigurationsFromAssembly(typeof(ApplicationDbContext).Assembly);

        // Decimal precision global rule
        foreach (var property in builder.Model.GetEntityTypes()
            .SelectMany(t => t.GetProperties())
            .Where(p => p.ClrType == typeof(decimal) || p.ClrType == typeof(decimal?)))
        {
            property.SetColumnType("decimal(18,6)");
        }
    }
}