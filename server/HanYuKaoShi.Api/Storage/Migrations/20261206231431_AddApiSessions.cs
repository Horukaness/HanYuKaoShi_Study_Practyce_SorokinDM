using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace HanYuKaoShi.Api.Storage.Migrations
{
    public partial class AddApiSessions : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.EnsureSchema(
                name: "api");

            migrationBuilder.CreateTable(
                name: "auth_session",
                schema: "api",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    user_id = table.Column<Guid>(type: "uuid", nullable: false),
                    access_token_hash = table.Column<string>(type: "character varying(64)", maxLength: 64, nullable: false),
                    created_at = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    access_expires_at = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    expires_at = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    revoked_at = table.Column<DateTime>(type: "timestamp with time zone", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_auth_session", x => x.id);
                    table.CheckConstraint("ck_auth_session_dates", "created_at < expires_at AND access_expires_at <= expires_at");
                    table.ForeignKey(
                        name: "FK_auth_session_app_user_user_id",
                        column: x => x.user_id,
                        principalSchema: "hanyu",
                        principalTable: "app_user",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "refresh_token",
                schema: "api",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    session_id = table.Column<Guid>(type: "uuid", nullable: false),
                    token_hash = table.Column<string>(type: "character varying(64)", maxLength: 64, nullable: false),
                    created_at = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    used_at = table.Column<DateTime>(type: "timestamp with time zone", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_refresh_token", x => x.id);
                    table.ForeignKey(
                        name: "FK_refresh_token_auth_session_session_id",
                        column: x => x.session_id,
                        principalSchema: "api",
                        principalTable: "auth_session",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "IX_auth_session_access_token_hash",
                schema: "api",
                table: "auth_session",
                column: "access_token_hash",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_auth_session_user_id",
                schema: "api",
                table: "auth_session",
                column: "user_id");

            migrationBuilder.CreateIndex(
                name: "IX_refresh_token_session_id",
                schema: "api",
                table: "refresh_token",
                column: "session_id");

            migrationBuilder.CreateIndex(
                name: "IX_refresh_token_token_hash",
                schema: "api",
                table: "refresh_token",
                column: "token_hash",
                unique: true);

            migrationBuilder.Sql("""
                ALTER SCHEMA api OWNER TO hanyu_owner;
                ALTER TABLE api.auth_session OWNER TO hanyu_owner;
                ALTER TABLE api.refresh_token OWNER TO hanyu_owner;
                REVOKE ALL ON SCHEMA api FROM PUBLIC;
                REVOKE ALL ON api.auth_session, api.refresh_token FROM PUBLIC;
                GRANT USAGE ON SCHEMA api TO hanyu_api;
                GRANT SELECT, INSERT, UPDATE ON api.auth_session, api.refresh_token TO hanyu_api;
                """);
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "refresh_token",
                schema: "api");

            migrationBuilder.DropTable(
                name: "auth_session",
                schema: "api");
        }
    }
}
