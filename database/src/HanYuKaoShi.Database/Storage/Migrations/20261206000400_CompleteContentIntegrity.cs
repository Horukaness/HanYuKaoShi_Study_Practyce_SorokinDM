using Microsoft.EntityFrameworkCore.Migrations;

namespace HanYuKaoShi.Database.Storage.Migrations;

public partial class CompleteContentIntegrity : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        var assembly = typeof(CompleteContentIntegrity).Assembly;
        var name = assembly.GetManifestResourceNames()
            .Single(resource => resource.EndsWith("015_content_integrity.sql"));
        using var stream = assembly.GetManifestResourceStream(name)!;
        using var reader = new StreamReader(stream);
        migrationBuilder.Sql(reader.ReadToEnd());
    }

    protected override void Down(MigrationBuilder migrationBuilder)
    {
        throw new NotSupportedException("Откат выполняется из резервной копии с сохранением опубликованных пакетов.");
    }
}
