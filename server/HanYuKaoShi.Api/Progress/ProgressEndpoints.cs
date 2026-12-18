using System.Security.Claims;
using System.Text.Json;
using HanYuKaoShi.Api.Storage;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace HanYuKaoShi.Api.Progress;

public static class ProgressEndpoints
{
    public static void MapProgressEndpoints(this WebApplication app)
    {
        var group = app.MapGroup("/api/progress").RequireAuthorization();
        group.MapGet("/results", async (ClaimsPrincipal principal, ProgressRepository repository, CancellationToken cancellationToken, long after = 0, int limit = 20) =>
        {
            if (after < 0 || limit is < 1 or > 50) return Results.Problem(statusCode: 400, title: "Неверные параметры истории.");
            var user = Guid.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!);
            var rows = await repository.History(user, after, limit, cancellationToken);
            return Results.Ok(new
            {
                userId = user,
                items = rows.Select(row => new
                {
                    sequence = row.Sequence,
                    eventId = row.EventId,
                    payload = JsonSerializer.Deserialize<JsonElement>(row.Payload),
                    result = JsonSerializer.Deserialize<JsonElement>(row.Result)
                })
            });
        });
        group.MapGet("/learning", async (ClaimsPrincipal principal, LearningRepository repository, CancellationToken cancellationToken) =>
            Results.Json(JsonSerializer.Deserialize<JsonElement>(await repository.State(Guid.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!), cancellationToken))));
        group.MapPost("/learning", async (LearningRequest request, ClaimsPrincipal principal, LearningRepository repository, CancellationToken cancellationToken) =>
        {
            try { return Results.Json(JsonSerializer.Deserialize<JsonElement>(await repository.Save(Guid.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!), request, cancellationToken))); }
            catch (ArgumentException) { return Results.Problem(statusCode: 422, title: "Неверные данные обучения."); }
            catch (PostgresException exception) when (exception.SqlState is "40001" or "23505")
            { return Results.Problem(statusCode: 409, title: "Прогресс изменился на другом устройстве. Получите актуальные данные."); }
            catch (PostgresException exception) when (exception.SqlState is "23514" or "22023" or "P0002" or "42501")
            { return Results.Problem(statusCode: 422, title: "Событие обучения не соответствует сохранённому прогрессу."); }
        });
        group.MapPost("/results", async (ProgressRequest request, ClaimsPrincipal principal,
            ProgressRepository repository, CancellationToken cancellationToken) =>
        {
            try
            {
                var result = await repository.Save(Guid.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!), request, cancellationToken);
                return Results.Json(JsonSerializer.Deserialize<JsonElement>(result));
            }
            catch (ArgumentException) { return Results.Problem(statusCode: 422, title: "Результат не соответствует учебным материалам."); }
            catch (PostgresException exception) when (exception.SqlState is "23505" or "40001")
            { return Results.Problem(statusCode: 409, title: "Событие конфликтует с сохранёнными данными."); }
            catch (PostgresException exception) when (exception.SqlState is "23514" or "22023" or "P0002" or "42501")
            { return Results.Problem(statusCode: 422, title: "Не удалось подтвердить результат по учебным материалам."); }
        });
    }
}
