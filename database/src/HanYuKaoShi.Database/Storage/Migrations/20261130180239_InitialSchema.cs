using Microsoft.EntityFrameworkCore.Migrations;
namespace HanYuKaoShi.Database.Storage.Migrations;

public partial class InitialSchema : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        var assembly = typeof(InitialSchema).Assembly;
        string[] scripts =
        [
            "001_schema.sql", "002_reference_data.sql", "003_integrity.sql",
            "004_operations.sql", "005_content.sql", "006_reporting.sql",
            "007_security.sql", "009_workflows.sql"
        ];
        foreach (var script in scripts)
        {
            var name = assembly.GetManifestResourceNames().Single(n => n.EndsWith(script));
            using var stream = assembly.GetManifestResourceStream(name)!;
            using var reader = new StreamReader(stream);
            migrationBuilder.Sql(reader.ReadToEnd());
        }
    }
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.Sql("DROP SCHEMA hanyu CASCADE");
    }
}
