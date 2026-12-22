using System.Net;
using System.Text.Json.Serialization;
using System.Threading.RateLimiting;
using HanYuKaoShi.Api.Accounts;
using HanYuKaoShi.Api.Content;
using HanYuKaoShi.Api.Progress;
using HanYuKaoShi.Api.Http;
using HanYuKaoShi.Api.Sessions;
using HanYuKaoShi.Api.Storage;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;

var migrate = args.Contains("--migrate");
var applicationArgs = args.Where(argument => argument != "--migrate").ToArray();
var builder = WebApplication.CreateBuilder(applicationArgs);
var configurationPath = Environment.GetEnvironmentVariable("HANYU_CONFIG");
if (!string.IsNullOrWhiteSpace(configurationPath))
    builder.Configuration.AddJsonFile(Path.GetFullPath(configurationPath), optional: false, reloadOnChange: false);
builder.Configuration.AddEnvironmentVariables().AddCommandLine(applicationArgs);
var connection = builder.Configuration.GetConnectionString("Hanyu")
    ?? throw new InvalidOperationException("Не задано подключение ConnectionStrings:Hanyu.");

builder.WebHost.ConfigureKestrel(options => options.Limits.MaxRequestBodySize = 8 * 1024 * 1024);
// A service account may not have a writable Windows profile.
var keyDirectory = builder.Configuration["DataProtection:KeyDirectory"];
if (OperatingSystem.IsWindows() && !string.IsNullOrWhiteSpace(keyDirectory))
{
    if (!Path.IsPathFullyQualified(keyDirectory))
        throw new InvalidOperationException("Укажите абсолютный путь к каталогу ключей Data Protection.");
    builder.Services.AddDataProtection()
        .PersistKeysToFileSystem(Directory.CreateDirectory(keyDirectory))
        .ProtectKeysWithDpapi();
}
builder.Services.AddDbContext<ApiDbContext>(options => options.UseNpgsql(connection,
    postgres => postgres.MigrationsHistoryTable("__EFMigrationsHistory", "api")));
builder.Services.AddOptions<AuthSessionOptions>().BindConfiguration("Sessions").ValidateDataAnnotations().ValidateOnStart();
builder.Services.AddSingleton(TimeProvider.System);
builder.Services.AddSingleton<PasswordService>();
builder.Services.AddScoped<AccountRepository>();
builder.Services.AddScoped<ContentRepository>();
builder.Services.AddScoped<ProgressRepository>();
builder.Services.AddScoped<LearningRepository>();
builder.Services.AddScoped<ContentAdminRepository>();
builder.Services.AddOptions<ContentStorageOptions>().BindConfiguration("Content");
builder.Services.AddSingleton<ContentFileStore>();
builder.Services.AddScoped<SessionService>();
builder.Services.AddAuthentication(SessionAuthenticationHandler.SchemeName)
    .AddScheme<AuthenticationSchemeOptions, SessionAuthenticationHandler>(SessionAuthenticationHandler.SchemeName, _ => { });
builder.Services.AddAuthorizationBuilder().AddPolicy("ContentAdmin", policy => policy.RequireRole("content_admin"));
builder.Services.AddExceptionHandler<ApiExceptionHandler>();
builder.Services.AddProblemDetails();
builder.Services.ConfigureHttpJsonOptions(options =>
    options.SerializerOptions.UnmappedMemberHandling = JsonUnmappedMemberHandling.Disallow);
builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    options.OnRejected = async (rejection, cancellationToken) =>
    {
        if (rejection.Lease.TryGetMetadata(MetadataName.RetryAfter, out var retryAfter))
            rejection.HttpContext.Response.Headers.RetryAfter = Math.Ceiling(retryAfter.TotalSeconds).ToString();
        await Results.Problem(statusCode: 429, title: "Слишком много попыток. Повторите запрос позже.")
            .ExecuteAsync(rejection.HttpContext);
    };
    options.AddPolicy("authentication", context => RateLimitPartition.GetFixedWindowLimiter(
        context.Connection.RemoteIpAddress?.ToString() ?? "unknown", _ => new FixedWindowRateLimiterOptions
        {
            PermitLimit = 30,
            Window = TimeSpan.FromMinutes(1),
            QueueLimit = 0,
            AutoReplenishment = true
        }));
});

var app = builder.Build();
if (migrate)
{
    await using var scope = app.Services.CreateAsyncScope();
    await scope.ServiceProvider.GetRequiredService<ApiDbContext>().Database.MigrateAsync();
    return;
}

app.UseExceptionHandler();
app.Use(async (context, next) =>
{
    var localDevelopment = app.Environment.IsDevelopment() &&
        context.Connection.RemoteIpAddress is { } address && IPAddress.IsLoopback(address);
    if (!context.Request.IsHttps && !localDevelopment)
    {
        await Results.Problem(statusCode: 400, title: "Для подключения требуется HTTPS.").ExecuteAsync(context);
        return;
    }
    context.Response.Headers.CacheControl = "no-store";
    context.Response.OnStarting(() =>
    {
        if (context.Response.StatusCode == 401) context.Response.Headers.WWWAuthenticate = "Bearer";
        return Task.CompletedTask;
    });
    await next(context);
});
app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();
app.MapGet("/health", async (ApiDbContext database, CancellationToken cancellationToken) =>
    await database.Database.CanConnectAsync(cancellationToken)
        ? Results.Ok(new { status = "ok", database = "available" })
        : Results.Problem(statusCode: 503, title: "База данных недоступна."));
app.MapAccountEndpoints();
app.MapProfileEndpoints();
app.MapContentEndpoints();
app.MapProgressEndpoints();
app.MapContentAdminEndpoints();
app.Run();
