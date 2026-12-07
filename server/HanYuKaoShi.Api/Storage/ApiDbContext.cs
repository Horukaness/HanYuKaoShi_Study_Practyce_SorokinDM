using Microsoft.EntityFrameworkCore;

namespace HanYuKaoShi.Api.Storage;

public sealed class ApiDbContext(DbContextOptions<ApiDbContext> options) : DbContext(options);
