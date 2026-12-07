using System.Net;
using HanYuKaoShi.Api.Http;
using HanYuKaoShi.Api.Storage;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);
var configurationPath = Environment.GetEnvironmentVariable("HANYU_CONFIG");
if (!string.IsNullOrWhiteSpace(configurationPath))
    builder.Configuration.AddJsonFile(Path.GetFullPath(configurationPath), optional: false, reloadOnChange: false);
builder.Configuration.AddEnvironmentVariables().AddCommandLine(args);
var connection = builder.Configuration.GetConnectionString("Hanyu")
    ?? throw new InvalidOperationException("Не задано подключение ConnectionStrings:Hanyu.");

builder.WebHost.ConfigureKestrel(options => options.Limits.MaxRequestBodySize = 16 * 1024);
builder.Services.AddDbContext<ApiDbContext>(options => options.UseNpgsql(connection));
builder.Services.AddExceptionHandler<ApiExceptionHandler>();
builder.Services.AddProblemDetails();

var app = builder.Build();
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
    await next(context);
});
app.MapGet("/health", async (ApiDbContext database, CancellationToken cancellationToken) =>
    await database.Database.CanConnectAsync(cancellationToken)
        ? Results.Ok(new { status = "ok", database = "available" })
        : Results.Problem(statusCode: 503, title: "База данных недоступна."));
app.Run();
