using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

namespace HanYuKaoShi.Database.Storage.Migrations;

[DbContext(typeof(HanYuDbContext))]
[Migration("20261206000300_RemoveExtraRoles")]
public class RemoveExtraRoles : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        var assembly = typeof(RemoveExtraRoles).Assembly;
        var name = assembly.GetManifestResourceNames()
            .Single(resource => resource.EndsWith("014_remove_extra_roles.sql"));
        using var stream = assembly.GetManifestResourceStream(name)!;
        using var reader = new StreamReader(stream);
        migrationBuilder.Sql(reader.ReadToEnd());
    }

    protected override void Down(MigrationBuilder migrationBuilder)
    {
        throw new NotSupportedException("Восстановление удалённых ролей выполняется из резервной копии прав доступа.");
    }
}
