using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

namespace HanYuKaoShi.Api.Storage.Migrations;

[DbContext(typeof(ApiDbContext))]
[Migration("20261210000200_AddLearningEvents")]
public sealed class AddLearningEvents : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder) => migrationBuilder.Sql("""
        CREATE TABLE api.learning_event(event_id uuid PRIMARY KEY,user_id uuid NOT NULL REFERENCES hanyu.app_user(id),
            fingerprint text NOT NULL,result_json jsonb NOT NULL);
        ALTER TABLE api.learning_event ENABLE ROW LEVEL SECURITY;
        CREATE POLICY learning_own ON api.learning_event TO hanyu_api USING(user_id=hanyu.current_actor()) WITH CHECK(user_id=hanyu.current_actor());
        GRANT SELECT,INSERT ON api.learning_event TO hanyu_api;
        """);
    protected override void Down(MigrationBuilder migrationBuilder) => migrationBuilder.Sql("DROP TABLE api.learning_event");
}
