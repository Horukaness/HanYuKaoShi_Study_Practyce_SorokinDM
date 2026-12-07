using HanYuKaoShi.Api.Accounts;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;

namespace HanYuKaoShi.Api.Storage;

public sealed class ApiDbContext(DbContextOptions<ApiDbContext> options) : DbContext(options)
{
    public DbSet<AppUser> Users => Set<AppUser>();

    public async Task<IDbContextTransaction> BeginApiTransaction(Guid userId, CancellationToken cancellationToken)
    {
        var transaction = await Database.BeginTransactionAsync(cancellationToken);
        try
        {
            await Database.ExecuteSqlRawAsync("SET LOCAL ROLE hanyu_api", cancellationToken);
            await Database.ExecuteSqlInterpolatedAsync(
                $"SELECT set_config('hanyu.user_id', {userId.ToString()}, true)", cancellationToken);
            return transaction;
        }
        catch
        {
            await transaction.DisposeAsync();
            throw;
        }
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        var user = modelBuilder.Entity<AppUser>();
        user.ToTable("app_user", "hanyu", table => table.ExcludeFromMigrations());
        user.HasKey(x => x.Id);
        user.Property(x => x.Id).HasColumnName("id");
        user.Property(x => x.Email).HasColumnName("email");
        user.Property(x => x.DisplayName).HasColumnName("display_name");
        user.Property(x => x.RoleCode).HasColumnName("role_code");
        user.Property(x => x.Status).HasColumnName("status");
        user.Property(x => x.CreatedAt).HasColumnName("created_at");
    }
}
