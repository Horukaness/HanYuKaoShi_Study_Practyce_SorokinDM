using HanYuKaoShi.Api.Accounts;
using HanYuKaoShi.Api.Sessions;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;

namespace HanYuKaoShi.Api.Storage;

public sealed class ApiDbContext(DbContextOptions<ApiDbContext> options) : DbContext(options)
{
    public DbSet<AppUser> Users => Set<AppUser>();
    public DbSet<AuthSession> Sessions => Set<AuthSession>();
    public DbSet<RefreshToken> RefreshTokens => Set<RefreshToken>();

    public async Task<IDbContextTransaction> BeginApiTransaction(Guid? userId, CancellationToken cancellationToken,
        bool contentAdmin = false)
    {
        var transaction = await Database.BeginTransactionAsync(cancellationToken);
        try
        {
            await Database.ExecuteSqlRawAsync(contentAdmin
                ? "SET LOCAL ROLE hanyu_content_admin"
                : "SET LOCAL ROLE hanyu_api", cancellationToken);
            var actor = userId?.ToString() ?? "";
            await Database.ExecuteSqlInterpolatedAsync(
                $"SELECT set_config('hanyu.user_id', {actor}, true)", cancellationToken);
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

        var session = modelBuilder.Entity<AuthSession>();
        session.ToTable("auth_session", "api", table =>
        {
            table.HasCheckConstraint("ck_auth_session_dates", "created_at < expires_at AND access_expires_at <= expires_at");
        });
        session.HasKey(x => x.Id);
        session.Property(x => x.Id).HasColumnName("id");
        session.Property(x => x.UserId).HasColumnName("user_id");
        session.Property(x => x.AccessTokenHash).HasColumnName("access_token_hash").HasMaxLength(64);
        session.Property(x => x.CreatedAt).HasColumnName("created_at");
        session.Property(x => x.AccessExpiresAt).HasColumnName("access_expires_at");
        session.Property(x => x.ExpiresAt).HasColumnName("expires_at");
        session.Property(x => x.RevokedAt).HasColumnName("revoked_at");
        session.HasIndex(x => x.AccessTokenHash).IsUnique();
        session.HasOne<AppUser>().WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Restrict);

        var refresh = modelBuilder.Entity<RefreshToken>();
        refresh.ToTable("refresh_token", "api");
        refresh.HasKey(x => x.Id);
        refresh.Property(x => x.Id).HasColumnName("id");
        refresh.Property(x => x.SessionId).HasColumnName("session_id");
        refresh.Property(x => x.TokenHash).HasColumnName("token_hash").HasMaxLength(64);
        refresh.Property(x => x.CreatedAt).HasColumnName("created_at");
        refresh.Property(x => x.UsedAt).HasColumnName("used_at");
        refresh.HasIndex(x => x.TokenHash).IsUnique();
        refresh.HasOne<AuthSession>().WithMany().HasForeignKey(x => x.SessionId).OnDelete(DeleteBehavior.Restrict);
    }
}
