using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;
using System.Text.Json;

namespace HanYuKaoShi.Api.Storage;

public sealed class ApiDbContextFactory : IDesignTimeDbContextFactory<ApiDbContext>
{
    public ApiDbContext CreateDbContext(string[] args)
    {
        var connection = Environment.GetEnvironmentVariable("ConnectionStrings__Hanyu");
        var path = Environment.GetEnvironmentVariable("HANYU_CONFIG");
        if (string.IsNullOrWhiteSpace(connection) && !string.IsNullOrWhiteSpace(path))
        {
            using var configuration = JsonDocument.Parse(File.ReadAllText(Path.GetFullPath(path)));
            connection = configuration.RootElement.GetProperty("ConnectionStrings").GetProperty("Hanyu").GetString();
        }
        if (string.IsNullOrWhiteSpace(connection))
            throw new InvalidOperationException("Не задано подключение ConnectionStrings:Hanyu.");
        return new ApiDbContext(new DbContextOptionsBuilder<ApiDbContext>()
            .UseNpgsql(connection, options => options.MigrationsHistoryTable("__EFMigrationsHistory", "api"))
            .Options);
    }
}
