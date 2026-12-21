using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

namespace HanYuKaoShi.Api.Storage.Migrations;

[DbContext(typeof(ApiDbContext))]
[Migration("20261212000200_AddSupplementaryVocabulary")]
public sealed class AddSupplementaryVocabulary : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder) => migrationBuilder.Sql(
        "ALTER TABLE hanyu.word ADD COLUMN is_supplemental boolean NOT NULL DEFAULT false;");

    protected override void Down(MigrationBuilder migrationBuilder) => migrationBuilder.Sql(
        "ALTER TABLE hanyu.word DROP COLUMN is_supplemental;");
}
