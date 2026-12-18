using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

namespace HanYuKaoShi.Api.Storage.Migrations;

[DbContext(typeof(ApiDbContext))]
[Migration("20261210000300_AddHistoricalContentAccess")]
public sealed class AddHistoricalContentAccess : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder) => migrationBuilder.Sql("""
        GRANT USAGE ON SCHEMA api TO hanyu_owner;
        GRANT SELECT ON api.progress_event TO hanyu_owner;
        CREATE POLICY history_owner ON api.progress_event FOR SELECT TO hanyu_owner USING(user_id=hanyu.current_actor());
        CREATE OR REPLACE FUNCTION hanyu.can_read_version(p_version uuid) RETURNS boolean
        LANGUAGE sql STABLE SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
          SELECT EXISTS(SELECT 1 FROM hanyu.content_version WHERE id=p_version AND status='published')
            OR EXISTS(SELECT 1 FROM hanyu.learning_attempt WHERE content_version_id=p_version AND user_id=hanyu.current_actor())
            OR EXISTS(SELECT 1 FROM hanyu.exercise_result WHERE content_version_id=p_version AND user_id=hanyu.current_actor())
            OR EXISTS(SELECT 1 FROM api.progress_event WHERE version_id=p_version AND user_id=hanyu.current_actor())
        $$;
        CREATE FUNCTION api.progress_content(p_user uuid,p_version uuid) RETURNS jsonb
        LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
        BEGIN
          PERFORM hanyu.assert_actor(p_user);
          RETURN (SELECT frozen_payload FROM hanyu.content_version WHERE id=p_version AND status IN ('published','archived'));
        END $$;
        ALTER FUNCTION api.progress_content(uuid,uuid) OWNER TO hanyu_owner;
        REVOKE ALL ON FUNCTION api.progress_content(uuid,uuid) FROM PUBLIC;
        GRANT EXECUTE ON FUNCTION api.progress_content(uuid,uuid) TO hanyu_api;
        """);
    protected override void Down(MigrationBuilder migrationBuilder) => migrationBuilder.Sql("""
        DROP FUNCTION api.progress_content(uuid,uuid);
        CREATE OR REPLACE FUNCTION hanyu.can_read_version(p_version uuid) RETURNS boolean
        LANGUAGE sql STABLE SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
          SELECT EXISTS(SELECT 1 FROM hanyu.content_version WHERE id=p_version AND status='published')
            OR EXISTS(SELECT 1 FROM hanyu.learning_attempt WHERE content_version_id=p_version AND user_id=hanyu.current_actor())
            OR EXISTS(SELECT 1 FROM hanyu.exercise_result WHERE content_version_id=p_version AND user_id=hanyu.current_actor())
        $$;
        DROP POLICY history_owner ON api.progress_event;
        """);
}
