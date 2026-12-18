using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

namespace HanYuKaoShi.Api.Storage.Migrations;

[DbContext(typeof(ApiDbContext))]
[Migration("20261210000100_AddProgressEvents")]
public sealed class AddProgressEvents : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder) => migrationBuilder.Sql("""
        CREATE TABLE api.progress_event (
            sequence bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
            event_id uuid NOT NULL UNIQUE, user_id uuid NOT NULL REFERENCES hanyu.app_user(id),
            device_id uuid NOT NULL, source_id uuid NOT NULL, source_kind text NOT NULL,
            version_id uuid NOT NULL REFERENCES hanyu.content_version(id),
            fingerprint text NOT NULL, payload_json jsonb NOT NULL, result_json jsonb NOT NULL,
            received_at timestamptz NOT NULL DEFAULT now(), UNIQUE(user_id,source_kind,source_id));
        CREATE INDEX ix_progress_user_sequence ON api.progress_event(user_id,sequence);
        ALTER TABLE api.progress_event ENABLE ROW LEVEL SECURITY;
        CREATE POLICY progress_own ON api.progress_event TO hanyu_api
          USING(user_id=hanyu.current_actor()) WITH CHECK(user_id=hanyu.current_actor());
        GRANT SELECT,INSERT ON api.progress_event TO hanyu_api;
        GRANT USAGE ON SEQUENCE api.progress_event_sequence_seq TO hanyu_api;
        """);

    protected override void Down(MigrationBuilder migrationBuilder) => migrationBuilder.Sql("DROP TABLE api.progress_event");
}
