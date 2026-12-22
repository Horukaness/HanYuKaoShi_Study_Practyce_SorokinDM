using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

namespace HanYuKaoShi.Database.Storage.Migrations;

[DbContext(typeof(HanYuDbContext))]
[Migration("20261206000216_RefineContentConstraints")]
public class RefineContentConstraints : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        var assembly = typeof(RefineContentConstraints).Assembly;
        var resourceName = assembly.GetManifestResourceNames()
            .Single(name => name.EndsWith("013_content_constraints.sql"));
        using var stream = assembly.GetManifestResourceStream(resourceName)!;
        using var reader = new StreamReader(stream);
        migrationBuilder.Sql(reader.ReadToEnd());
    }

    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.Sql("""
            ALTER TABLE hanyu.hsk_level
                DROP CONSTRAINT hsk_level_id_check,
                ADD CONSTRAINT hsk_level_id_check CHECK (id BETWEEN 1 AND 3);

            ALTER TABLE hanyu.task_option
                DROP CONSTRAINT task_option_text_value_check,
                ADD CONSTRAINT task_option_text_value_check
                    CHECK (btrim(text_value) <> '');
            """);
    }
}
