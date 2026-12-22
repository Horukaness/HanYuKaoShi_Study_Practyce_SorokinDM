using Microsoft.EntityFrameworkCore.Migrations;

namespace HanYuKaoShi.Database.Storage.Migrations;

public partial class SimplifyStorage : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        var assembly = typeof(SimplifyStorage).Assembly;
        var name = assembly.GetManifestResourceNames()
            .Single(resource => resource.EndsWith("016_simplify_storage.sql"));
        using var stream = assembly.GetManifestResourceStream(name)!;
        using var reader = new StreamReader(stream);
        migrationBuilder.Sql(reader.ReadToEnd());
    }

    protected override void Down(MigrationBuilder migrationBuilder)
    {
        throw new NotSupportedException("Удалённые журналы не восстанавливаются обратной миграцией.");
    }
}
