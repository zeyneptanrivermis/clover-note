using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace CleanArchitecture.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class AddNoteDescription : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "Description",
                table: "Notes",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "NoteId1",
                table: "Comments",
                type: "uuid",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_Comments_NoteId1",
                table: "Comments",
                column: "NoteId1");

            migrationBuilder.AddForeignKey(
                name: "FK_Comments_Notes_NoteId1",
                table: "Comments",
                column: "NoteId1",
                principalTable: "Notes",
                principalColumn: "Id");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Comments_Notes_NoteId1",
                table: "Comments");

            migrationBuilder.DropIndex(
                name: "IX_Comments_NoteId1",
                table: "Comments");

            migrationBuilder.DropColumn(
                name: "Description",
                table: "Notes");

            migrationBuilder.DropColumn(
                name: "NoteId1",
                table: "Comments");
        }
    }
}
