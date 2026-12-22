using Microsoft.EntityFrameworkCore.Migrations;
namespace HanYuKaoShi.Database.Storage.Migrations;

public partial class AlignArchitecture : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        var assembly = typeof(AlignArchitecture).Assembly;
        var name = assembly.GetManifestResourceNames().Single(n => n.EndsWith("012_architecture_alignment.sql"));
        using var stream = assembly.GetManifestResourceStream(name)!;
        using var reader = new StreamReader(stream);
        migrationBuilder.Sql(reader.ReadToEnd());
    }
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        throw new NotSupportedException("Откат изменений требует восстановления резервной копии, чтобы сохранить историю синхронизации.");
    }
}
