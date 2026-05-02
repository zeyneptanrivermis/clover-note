using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace CleanArchitecture.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class AddCommunityIdToRepository : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Guid>(
                name: "CommunityId",
                table: "Repositories",
                type: "uuid",
                nullable: true);

            migrationBuilder.AlterColumn<string>(
                name: "RuleName",
                table: "CommunityRule",
                type: "character varying(60)",
                maxLength: 60,
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.AlterColumn<string>(
                name: "RuleDescription",
                table: "CommunityRule",
                type: "character varying(100)",
                maxLength: 100,
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.CreateIndex(
                name: "IX_Repositories_CommunityId",
                table: "Repositories",
                column: "CommunityId");

            migrationBuilder.AddForeignKey(
                name: "FK_Repositories_Communities_CommunityId",
                table: "Repositories",
                column: "CommunityId",
                principalTable: "Communities",
                principalColumn: "Id",
                onDelete: ReferentialAction.SetNull);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Repositories_Communities_CommunityId",
                table: "Repositories");

            migrationBuilder.DropIndex(
                name: "IX_Repositories_CommunityId",
                table: "Repositories");

            migrationBuilder.DropColumn(
                name: "CommunityId",
                table: "Repositories");

            migrationBuilder.AlterColumn<string>(
                name: "RuleName",
                table: "CommunityRule",
                type: "text",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "character varying(60)",
                oldMaxLength: 60);

            migrationBuilder.AlterColumn<string>(
                name: "RuleDescription",
                table: "CommunityRule",
                type: "text",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "character varying(100)",
                oldMaxLength: 100);
        }
    }
}
