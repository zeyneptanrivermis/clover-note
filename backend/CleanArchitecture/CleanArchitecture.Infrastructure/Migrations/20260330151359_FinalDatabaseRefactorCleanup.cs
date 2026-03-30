using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace CleanArchitecture.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class FinalDatabaseRefactorCleanup : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_NoteVersions_Users_CreatedBy",
                table: "NoteVersions");

            migrationBuilder.DropIndex(
                name: "IX_NoteVersions_CreatedBy",
                table: "NoteVersions");

            migrationBuilder.DropColumn(
                name: "CreatedAt",
                table: "UserProfiles");

            migrationBuilder.DropColumn(
                name: "UpdatedAt",
                table: "UserProfiles");

            migrationBuilder.DropColumn(
                name: "IsDeleted",
                table: "QaAnswers");

            migrationBuilder.DropColumn(
                name: "IsDeleted",
                table: "Posts");

            migrationBuilder.DropColumn(
                name: "IsDeleted",
                table: "PostComments");

            migrationBuilder.DropColumn(
                name: "IsDeleted",
                table: "Comments");

            migrationBuilder.RenameColumn(
                name: "CreatedAt",
                table: "PostReports",
                newName: "Created");

            migrationBuilder.RenameColumn(
                name: "CreatedAt",
                table: "Polls",
                newName: "Created");

            migrationBuilder.RenameColumn(
                name: "CreatedAt",
                table: "Notifications",
                newName: "Created");

            migrationBuilder.RenameColumn(
                name: "CreatedAt",
                table: "NoteVersions",
                newName: "Created");

            migrationBuilder.RenameColumn(
                name: "CreatedAt",
                table: "NoteSummaries",
                newName: "Created");

            migrationBuilder.RenameColumn(
                name: "CreatedAt",
                table: "CommunityJoinRequests",
                newName: "Created");

            migrationBuilder.RenameColumn(
                name: "CreatedAt",
                table: "CommentReports",
                newName: "Created");

            migrationBuilder.RenameColumn(
                name: "CreatedAt",
                table: "CalendarReminders",
                newName: "Created");

            migrationBuilder.AlterDatabase()
                .Annotation("Npgsql:PostgresExtension:uuid-ossp", ",,");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Users",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "UserProfiles",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<DateTime>(
                name: "CreatedAt",
                table: "UserBlocks",
                type: "timestamp with time zone",
                nullable: false,
                defaultValue: new DateTime(1, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified));

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "UserBadges",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Tags",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.Sql(@"ALTER TABLE ""RepositoryMembers"" ALTER COLUMN ""Role"" TYPE integer USING (CASE ""Role"" WHEN 'Admin' THEN 3 WHEN 'Contributor' THEN 2 WHEN 'Owner' THEN 4 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "Role",
                table: "RepositoryMembers",
                type: "integer",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.Sql(@"ALTER TABLE ""RepositoryInvitations"" ALTER COLUMN ""Status"" TYPE integer USING (CASE ""Status"" WHEN 'Accepted' THEN 2 WHEN 'Declined' THEN 3 WHEN 'Expired' THEN 4 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "Status",
                table: "RepositoryInvitations",
                type: "integer",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.Sql(@"ALTER TABLE ""RepositoryInvitations"" ALTER COLUMN ""Role"" TYPE integer USING (CASE ""Role"" WHEN 'Admin' THEN 3 WHEN 'Contributor' THEN 2 WHEN 'Owner' THEN 4 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "Role",
                table: "RepositoryInvitations",
                type: "integer",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "RepositoryInvitations",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.Sql(@"ALTER TABLE ""Repositories"" ALTER COLUMN ""Visibility"" TYPE integer USING (CASE ""Visibility"" WHEN 'Private' THEN 2 WHEN 'Shared' THEN 3 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "Visibility",
                table: "Repositories",
                type: "integer",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Repositories",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "RefreshTokens",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "QaAnswers",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<DateTime>(
                name: "DeletedAt",
                table: "QaAnswers",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.Sql(@"ALTER TABLE ""PushTokens"" ALTER COLUMN ""Platform"" TYPE integer USING (CASE ""Platform"" WHEN 'Android' THEN 2 WHEN 'Web' THEN 3 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "Platform",
                table: "PushTokens",
                type: "integer",
                maxLength: 50,
                nullable: false,
                oldClrType: typeof(string),
                oldType: "character varying(50)",
                oldMaxLength: 50);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "PushTokens",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.Sql(@"ALTER TABLE ""Posts"" ALTER COLUMN ""PostType"" TYPE integer USING (CASE ""PostType"" WHEN 'Poll' THEN 2 WHEN 'Event' THEN 3 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "PostType",
                table: "Posts",
                type: "integer",
                maxLength: 50,
                nullable: false,
                oldClrType: typeof(string),
                oldType: "character varying(50)",
                oldMaxLength: 50);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Posts",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<DateTime>(
                name: "DeletedAt",
                table: "Posts",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.Sql(@"ALTER TABLE ""PostReports"" ALTER COLUMN ""Status"" TYPE integer USING (CASE ""Status"" WHEN 'UnderReview' THEN 2 WHEN 'Resolved' THEN 3 WHEN 'Dismissed' THEN 4 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "Status",
                table: "PostReports",
                type: "integer",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "PostReports",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<string>(
                name: "CreatedBy",
                table: "PostReports",
                type: "text",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<DateTime>(
                name: "LastModified",
                table: "PostReports",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LastModifiedBy",
                table: "PostReports",
                type: "text",
                nullable: true);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "PostComments",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<DateTime>(
                name: "DeletedAt",
                table: "PostComments",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Polls",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<string>(
                name: "CreatedBy",
                table: "Polls",
                type: "text",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<DateTime>(
                name: "LastModified",
                table: "Polls",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LastModifiedBy",
                table: "Polls",
                type: "text",
                nullable: true);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "PollOptions",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.Sql(@"ALTER TABLE ""Notifications"" ALTER COLUMN ""ReferenceId"" TYPE uuid USING '00000000-0000-0000-0000-000000000000'::uuid");
            migrationBuilder.AlterColumn<Guid>(
                name: "ReferenceId",
                table: "Notifications",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Notifications",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<string>(
                name: "CreatedBy",
                table: "Notifications",
                type: "text",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<DateTime>(
                name: "LastModified",
                table: "Notifications",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LastModifiedBy",
                table: "Notifications",
                type: "text",
                nullable: true);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "NoteViews",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AlterColumn<string>(
                name: "CreatedBy",
                table: "NoteVersions",
                type: "text",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "NoteVersions",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<Guid>(
                name: "CreatorId",
                table: "NoteVersions",
                type: "uuid",
                nullable: false,
                defaultValue: new Guid("00000000-0000-0000-0000-000000000000"));

            migrationBuilder.AddColumn<DateTime>(
                name: "LastModified",
                table: "NoteVersions",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LastModifiedBy",
                table: "NoteVersions",
                type: "text",
                nullable: true);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "NoteSummaries",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<string>(
                name: "CreatedBy",
                table: "NoteSummaries",
                type: "text",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<DateTime>(
                name: "LastModified",
                table: "NoteSummaries",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LastModifiedBy",
                table: "NoteSummaries",
                type: "text",
                nullable: true);

            migrationBuilder.Sql(@"ALTER TABLE ""Notes"" ALTER COLUMN ""Visibility"" DROP DEFAULT; ALTER TABLE ""Notes"" ALTER COLUMN ""Visibility"" TYPE integer USING (CASE ""Visibility"" WHEN 'Private' THEN 2 WHEN 'Shared' THEN 3 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "Visibility",
                table: "Notes",
                type: "integer",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text",
                oldDefaultValue: "private");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Notes",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AlterColumn<string>(
                name: "Embedding",
                table: "NoteEmbeddings",
                type: "character varying(4000)",
                maxLength: 4000,
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "InlineComments",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<DateTime>(
                name: "CreatedAt",
                table: "Follows",
                type: "timestamp with time zone",
                nullable: false,
                defaultValue: new DateTime(1, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified));

            migrationBuilder.Sql(@"ALTER TABLE ""CommunityMembers"" ALTER COLUMN ""Role"" TYPE integer USING (CASE ""Role"" WHEN 'Moderator' THEN 2 WHEN 'Admin' THEN 3 WHEN 'Owner' THEN 4 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "Role",
                table: "CommunityMembers",
                type: "integer",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.Sql(@"ALTER TABLE ""CommunityJoinRequests"" ALTER COLUMN ""Status"" TYPE integer USING (CASE ""Status"" WHEN 'Approved' THEN 2 WHEN 'Rejected' THEN 3 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "Status",
                table: "CommunityJoinRequests",
                type: "integer",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.Sql(@"ALTER TABLE ""CommunityJoinRequests"" ALTER COLUMN ""ReviewedBy"" TYPE uuid USING NULL");
            migrationBuilder.AlterColumn<Guid>(
                name: "ReviewedBy",
                table: "CommunityJoinRequests",
                type: "uuid",
                nullable: true,
                oldClrType: typeof(int),
                oldType: "integer",
                oldNullable: true);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "CommunityJoinRequests",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<string>(
                name: "CreatedBy",
                table: "CommunityJoinRequests",
                type: "text",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<DateTime>(
                name: "LastModified",
                table: "CommunityJoinRequests",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LastModifiedBy",
                table: "CommunityJoinRequests",
                type: "text",
                nullable: true);

            migrationBuilder.Sql(@"ALTER TABLE ""CommunityInvitations"" ALTER COLUMN ""Status"" TYPE integer USING (CASE ""Status"" WHEN 'Accepted' THEN 2 WHEN 'Declined' THEN 3 WHEN 'Expired' THEN 4 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "Status",
                table: "CommunityInvitations",
                type: "integer",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "CommunityInvitations",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.Sql(@"ALTER TABLE ""Communities"" ALTER COLUMN ""Visibility"" TYPE integer USING (CASE ""Visibility"" WHEN 'Private' THEN 2 WHEN 'Shared' THEN 3 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "Visibility",
                table: "Communities",
                type: "integer",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Communities",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Comments",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<DateTime>(
                name: "DeletedAt",
                table: "Comments",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.Sql(@"ALTER TABLE ""CommentReports"" ALTER COLUMN ""Status"" TYPE integer USING (CASE ""Status"" WHEN 'UnderReview' THEN 2 WHEN 'Resolved' THEN 3 WHEN 'Dismissed' THEN 4 ELSE 1 END)");
            migrationBuilder.AlterColumn<int>(
                name: "Status",
                table: "CommentReports",
                type: "integer",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "CommentReports",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<string>(
                name: "CreatedBy",
                table: "CommentReports",
                type: "text",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<DateTime>(
                name: "LastModified",
                table: "CommentReports",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LastModifiedBy",
                table: "CommentReports",
                type: "text",
                nullable: true);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Collections",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.Sql(@"ALTER TABLE ""CalendarReminders"" ALTER COLUMN ""RemindBeforeMinutes"" TYPE integer USING 0");
            migrationBuilder.AlterColumn<int>(
                name: "RemindBeforeMinutes",
                table: "CalendarReminders",
                type: "integer",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "CalendarReminders",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<string>(
                name: "CreatedBy",
                table: "CalendarReminders",
                type: "text",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<DateTime>(
                name: "LastModified",
                table: "CalendarReminders",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LastModifiedBy",
                table: "CalendarReminders",
                type: "text",
                nullable: true);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "CalendarEvents",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Badges",
                type: "uuid",
                nullable: false,
                defaultValueSql: "uuid_generate_v1mc()",
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.CreateIndex(
                name: "IX_Users_IdentityId",
                table: "Users",
                column: "IdentityId",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_RefreshTokens_Token",
                table: "RefreshTokens",
                column: "Token",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_PushTokens_Token",
                table: "PushTokens",
                column: "Token",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_PostCommentLikes_PostCommentId",
                table: "PostCommentLikes",
                column: "PostCommentId");

            migrationBuilder.CreateIndex(
                name: "IX_Notifications_IsRead",
                table: "Notifications",
                column: "IsRead");

            migrationBuilder.CreateIndex(
                name: "IX_Notifications_UserId",
                table: "Notifications",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_NoteVersions_CreatorId",
                table: "NoteVersions",
                column: "CreatorId");

            migrationBuilder.CreateIndex(
                name: "IX_Notes_Visibility",
                table: "Notes",
                column: "Visibility");

            migrationBuilder.CreateIndex(
                name: "IX_Follows_FollowerId_FollowingId",
                table: "Follows",
                columns: new[] { "FollowerId", "FollowingId" });

            migrationBuilder.CreateIndex(
                name: "IX_CommunityTags_TagId",
                table: "CommunityTags",
                column: "TagId");

            migrationBuilder.CreateIndex(
                name: "IX_CommunityMembers_UserId",
                table: "CommunityMembers",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_CommentLikes_CommentId",
                table: "CommentLikes",
                column: "CommentId");

            migrationBuilder.CreateIndex(
                name: "IX_CalendarEvents_CommunityId",
                table: "CalendarEvents",
                column: "CommunityId");

            migrationBuilder.CreateIndex(
                name: "IX_CalendarEvents_NoteId",
                table: "CalendarEvents",
                column: "NoteId");

            migrationBuilder.CreateIndex(
                name: "IX_CalendarEvents_UserId",
                table: "CalendarEvents",
                column: "UserId");

            migrationBuilder.AddForeignKey(
                name: "FK_CalendarEvents_Communities_CommunityId",
                table: "CalendarEvents",
                column: "CommunityId",
                principalTable: "Communities",
                principalColumn: "Id");

            migrationBuilder.AddForeignKey(
                name: "FK_CalendarEvents_Notes_NoteId",
                table: "CalendarEvents",
                column: "NoteId",
                principalTable: "Notes",
                principalColumn: "Id");

            migrationBuilder.AddForeignKey(
                name: "FK_CalendarEvents_Users_UserId",
                table: "CalendarEvents",
                column: "UserId",
                principalTable: "Users",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_CommentLikes_Comments_CommentId",
                table: "CommentLikes",
                column: "CommentId",
                principalTable: "Comments",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_CommentLikes_Users_UserId",
                table: "CommentLikes",
                column: "UserId",
                principalTable: "Users",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_CommunityMembers_Users_UserId",
                table: "CommunityMembers",
                column: "UserId",
                principalTable: "Users",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_CommunityTags_Communities_CommunityId",
                table: "CommunityTags",
                column: "CommunityId",
                principalTable: "Communities",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_CommunityTags_Tags_TagId",
                table: "CommunityTags",
                column: "TagId",
                principalTable: "Tags",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_NoteVersions_Users_CreatorId",
                table: "NoteVersions",
                column: "CreatorId",
                principalTable: "Users",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_PostCommentLikes_PostComments_PostCommentId",
                table: "PostCommentLikes",
                column: "PostCommentId",
                principalTable: "PostComments",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_PostCommentLikes_Users_UserId",
                table: "PostCommentLikes",
                column: "UserId",
                principalTable: "Users",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_CalendarEvents_Communities_CommunityId",
                table: "CalendarEvents");

            migrationBuilder.DropForeignKey(
                name: "FK_CalendarEvents_Notes_NoteId",
                table: "CalendarEvents");

            migrationBuilder.DropForeignKey(
                name: "FK_CalendarEvents_Users_UserId",
                table: "CalendarEvents");

            migrationBuilder.DropForeignKey(
                name: "FK_CommentLikes_Comments_CommentId",
                table: "CommentLikes");

            migrationBuilder.DropForeignKey(
                name: "FK_CommentLikes_Users_UserId",
                table: "CommentLikes");

            migrationBuilder.DropForeignKey(
                name: "FK_CommunityMembers_Users_UserId",
                table: "CommunityMembers");

            migrationBuilder.DropForeignKey(
                name: "FK_CommunityTags_Communities_CommunityId",
                table: "CommunityTags");

            migrationBuilder.DropForeignKey(
                name: "FK_CommunityTags_Tags_TagId",
                table: "CommunityTags");

            migrationBuilder.DropForeignKey(
                name: "FK_NoteVersions_Users_CreatorId",
                table: "NoteVersions");

            migrationBuilder.DropForeignKey(
                name: "FK_PostCommentLikes_PostComments_PostCommentId",
                table: "PostCommentLikes");

            migrationBuilder.DropForeignKey(
                name: "FK_PostCommentLikes_Users_UserId",
                table: "PostCommentLikes");

            migrationBuilder.DropIndex(
                name: "IX_Users_IdentityId",
                table: "Users");

            migrationBuilder.DropIndex(
                name: "IX_RefreshTokens_Token",
                table: "RefreshTokens");

            migrationBuilder.DropIndex(
                name: "IX_PushTokens_Token",
                table: "PushTokens");

            migrationBuilder.DropIndex(
                name: "IX_PostCommentLikes_PostCommentId",
                table: "PostCommentLikes");

            migrationBuilder.DropIndex(
                name: "IX_Notifications_IsRead",
                table: "Notifications");

            migrationBuilder.DropIndex(
                name: "IX_Notifications_UserId",
                table: "Notifications");

            migrationBuilder.DropIndex(
                name: "IX_NoteVersions_CreatorId",
                table: "NoteVersions");

            migrationBuilder.DropIndex(
                name: "IX_Notes_Visibility",
                table: "Notes");

            migrationBuilder.DropIndex(
                name: "IX_Follows_FollowerId_FollowingId",
                table: "Follows");

            migrationBuilder.DropIndex(
                name: "IX_CommunityTags_TagId",
                table: "CommunityTags");

            migrationBuilder.DropIndex(
                name: "IX_CommunityMembers_UserId",
                table: "CommunityMembers");

            migrationBuilder.DropIndex(
                name: "IX_CommentLikes_CommentId",
                table: "CommentLikes");

            migrationBuilder.DropIndex(
                name: "IX_CalendarEvents_CommunityId",
                table: "CalendarEvents");

            migrationBuilder.DropIndex(
                name: "IX_CalendarEvents_NoteId",
                table: "CalendarEvents");

            migrationBuilder.DropIndex(
                name: "IX_CalendarEvents_UserId",
                table: "CalendarEvents");

            migrationBuilder.DropColumn(
                name: "CreatedAt",
                table: "UserBlocks");

            migrationBuilder.DropColumn(
                name: "DeletedAt",
                table: "QaAnswers");

            migrationBuilder.DropColumn(
                name: "DeletedAt",
                table: "Posts");

            migrationBuilder.DropColumn(
                name: "CreatedBy",
                table: "PostReports");

            migrationBuilder.DropColumn(
                name: "LastModified",
                table: "PostReports");

            migrationBuilder.DropColumn(
                name: "LastModifiedBy",
                table: "PostReports");

            migrationBuilder.DropColumn(
                name: "DeletedAt",
                table: "PostComments");

            migrationBuilder.DropColumn(
                name: "CreatedBy",
                table: "Polls");

            migrationBuilder.DropColumn(
                name: "LastModified",
                table: "Polls");

            migrationBuilder.DropColumn(
                name: "LastModifiedBy",
                table: "Polls");

            migrationBuilder.DropColumn(
                name: "CreatedBy",
                table: "Notifications");

            migrationBuilder.DropColumn(
                name: "LastModified",
                table: "Notifications");

            migrationBuilder.DropColumn(
                name: "LastModifiedBy",
                table: "Notifications");

            migrationBuilder.DropColumn(
                name: "CreatorId",
                table: "NoteVersions");

            migrationBuilder.DropColumn(
                name: "LastModified",
                table: "NoteVersions");

            migrationBuilder.DropColumn(
                name: "LastModifiedBy",
                table: "NoteVersions");

            migrationBuilder.DropColumn(
                name: "CreatedBy",
                table: "NoteSummaries");

            migrationBuilder.DropColumn(
                name: "LastModified",
                table: "NoteSummaries");

            migrationBuilder.DropColumn(
                name: "LastModifiedBy",
                table: "NoteSummaries");

            migrationBuilder.DropColumn(
                name: "CreatedAt",
                table: "Follows");

            migrationBuilder.DropColumn(
                name: "CreatedBy",
                table: "CommunityJoinRequests");

            migrationBuilder.DropColumn(
                name: "LastModified",
                table: "CommunityJoinRequests");

            migrationBuilder.DropColumn(
                name: "LastModifiedBy",
                table: "CommunityJoinRequests");

            migrationBuilder.DropColumn(
                name: "DeletedAt",
                table: "Comments");

            migrationBuilder.DropColumn(
                name: "CreatedBy",
                table: "CommentReports");

            migrationBuilder.DropColumn(
                name: "LastModified",
                table: "CommentReports");

            migrationBuilder.DropColumn(
                name: "LastModifiedBy",
                table: "CommentReports");

            migrationBuilder.DropColumn(
                name: "CreatedBy",
                table: "CalendarReminders");

            migrationBuilder.DropColumn(
                name: "LastModified",
                table: "CalendarReminders");

            migrationBuilder.DropColumn(
                name: "LastModifiedBy",
                table: "CalendarReminders");

            migrationBuilder.RenameColumn(
                name: "Created",
                table: "PostReports",
                newName: "CreatedAt");

            migrationBuilder.RenameColumn(
                name: "Created",
                table: "Polls",
                newName: "CreatedAt");

            migrationBuilder.RenameColumn(
                name: "Created",
                table: "Notifications",
                newName: "CreatedAt");

            migrationBuilder.RenameColumn(
                name: "Created",
                table: "NoteVersions",
                newName: "CreatedAt");

            migrationBuilder.RenameColumn(
                name: "Created",
                table: "NoteSummaries",
                newName: "CreatedAt");

            migrationBuilder.RenameColumn(
                name: "Created",
                table: "CommunityJoinRequests",
                newName: "CreatedAt");

            migrationBuilder.RenameColumn(
                name: "Created",
                table: "CommentReports",
                newName: "CreatedAt");

            migrationBuilder.RenameColumn(
                name: "Created",
                table: "CalendarReminders",
                newName: "CreatedAt");

            migrationBuilder.AlterDatabase()
                .OldAnnotation("Npgsql:PostgresExtension:uuid-ossp", ",,");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Users",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "UserProfiles",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AddColumn<DateTime>(
                name: "CreatedAt",
                table: "UserProfiles",
                type: "timestamp with time zone",
                nullable: false,
                defaultValue: new DateTime(1, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified));

            migrationBuilder.AddColumn<DateTime>(
                name: "UpdatedAt",
                table: "UserProfiles",
                type: "timestamp with time zone",
                nullable: false,
                defaultValue: new DateTime(1, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified));

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "UserBadges",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Tags",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<string>(
                name: "Role",
                table: "RepositoryMembers",
                type: "text",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<string>(
                name: "Status",
                table: "RepositoryInvitations",
                type: "text",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<string>(
                name: "Role",
                table: "RepositoryInvitations",
                type: "text",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "RepositoryInvitations",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<string>(
                name: "Visibility",
                table: "Repositories",
                type: "text",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Repositories",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "RefreshTokens",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "QaAnswers",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AddColumn<bool>(
                name: "IsDeleted",
                table: "QaAnswers",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AlterColumn<string>(
                name: "Platform",
                table: "PushTokens",
                type: "character varying(50)",
                maxLength: 50,
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer",
                oldMaxLength: 50);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "PushTokens",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<string>(
                name: "PostType",
                table: "Posts",
                type: "character varying(50)",
                maxLength: 50,
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer",
                oldMaxLength: 50);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Posts",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AddColumn<bool>(
                name: "IsDeleted",
                table: "Posts",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AlterColumn<string>(
                name: "Status",
                table: "PostReports",
                type: "text",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "PostReports",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "PostComments",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AddColumn<bool>(
                name: "IsDeleted",
                table: "PostComments",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Polls",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "PollOptions",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<int>(
                name: "ReferenceId",
                table: "Notifications",
                type: "integer",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Notifications",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "NoteViews",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "CreatedBy",
                table: "NoteVersions",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "NoteVersions",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "NoteSummaries",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<string>(
                name: "Visibility",
                table: "Notes",
                type: "text",
                nullable: false,
                defaultValue: "private",
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Notes",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<string>(
                name: "Embedding",
                table: "NoteEmbeddings",
                type: "text",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "character varying(4000)",
                oldMaxLength: 4000);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "InlineComments",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<string>(
                name: "Role",
                table: "CommunityMembers",
                type: "text",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<string>(
                name: "Status",
                table: "CommunityJoinRequests",
                type: "text",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<int>(
                name: "ReviewedBy",
                table: "CommunityJoinRequests",
                type: "integer",
                nullable: true,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldNullable: true);

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "CommunityJoinRequests",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<string>(
                name: "Status",
                table: "CommunityInvitations",
                type: "text",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "CommunityInvitations",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<string>(
                name: "Visibility",
                table: "Communities",
                type: "text",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Communities",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Comments",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AddColumn<bool>(
                name: "IsDeleted",
                table: "Comments",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AlterColumn<string>(
                name: "Status",
                table: "CommentReports",
                type: "text",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "CommentReports",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Collections",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "RemindBeforeMinutes",
                table: "CalendarReminders",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "CalendarReminders",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "CalendarEvents",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.AlterColumn<Guid>(
                name: "Id",
                table: "Badges",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldDefaultValueSql: "uuid_generate_v1mc()");

            migrationBuilder.CreateIndex(
                name: "IX_NoteVersions_CreatedBy",
                table: "NoteVersions",
                column: "CreatedBy");

            migrationBuilder.AddForeignKey(
                name: "FK_NoteVersions_Users_CreatedBy",
                table: "NoteVersions",
                column: "CreatedBy",
                principalTable: "Users",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }
    }
}
