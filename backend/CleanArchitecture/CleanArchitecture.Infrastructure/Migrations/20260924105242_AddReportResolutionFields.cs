using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace CleanArchitecture.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class AddReportResolutionFields : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "ActionNotes",
                table: "PostReports",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<DateTime>(
                name: "ResolvedAt",
                table: "PostReports",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "ResolvedBy",
                table: "PostReports",
                type: "uuid",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "ActionNotes",
                table: "CommentReports",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<DateTime>(
                name: "ResolvedAt",
                table: "CommentReports",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "ResolvedBy",
                table: "CommentReports",
                type: "uuid",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "ActionNotes",
                table: "PostReports");

            migrationBuilder.DropColumn(
                name: "ResolvedAt",
                table: "PostReports");

            migrationBuilder.DropColumn(
                name: "ResolvedBy",
                table: "PostReports");

            migrationBuilder.DropColumn(
                name: "ActionNotes",
                table: "CommentReports");

            migrationBuilder.DropColumn(
                name: "ResolvedAt",
                table: "CommentReports");

            migrationBuilder.DropColumn(
                name: "ResolvedBy",
                table: "CommentReports");
        }
    }
}
