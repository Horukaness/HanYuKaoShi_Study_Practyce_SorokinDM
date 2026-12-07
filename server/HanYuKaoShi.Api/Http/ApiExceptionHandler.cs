using System.Data.Common;
using Microsoft.AspNetCore.Diagnostics;

namespace HanYuKaoShi.Api.Http;

public sealed class ApiExceptionHandler(ILogger<ApiExceptionHandler> logger) : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(HttpContext context, Exception exception, CancellationToken cancellationToken)
    {
        var unavailable = exception is DbException || exception.InnerException is DbException;
        logger.LogError("Ошибка обработки запроса: {ErrorType}", exception.GetType().Name);
        await Results.Problem(statusCode: unavailable ? 503 : 500,
            title: unavailable ? "Сервис временно недоступен. Повторите попытку позже." : "Не удалось выполнить запрос.")
            .ExecuteAsync(context);
        return true;
    }
}
