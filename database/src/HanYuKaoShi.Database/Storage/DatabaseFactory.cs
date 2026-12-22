using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace HanYuKaoShi.Database.Storage;

public sealed class DatabaseFactory : IDesignTimeDbContextFactory<HanYuDbContext>
{
    public HanYuDbContext CreateDbContext(string[] args)
    {
        var connection = Environment.GetEnvironmentVariable("HANYU_CONNECTION_STRING")
            ?? throw new InvalidOperationException("Задайте HANYU_CONNECTION_STRING.");
        return new HanYuDbContext(new DbContextOptionsBuilder<HanYuDbContext>()
            .UseNpgsql(connection).Options);
    }
}
