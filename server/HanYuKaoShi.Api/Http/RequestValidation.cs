using System.ComponentModel.DataAnnotations;
using System.Text.Json;

namespace HanYuKaoShi.Api.Http;

public static class RequestValidation
{
    public static IResult? Validate(object request)
    {
        var results = new List<ValidationResult>();
        if (Validator.TryValidateObject(request, new ValidationContext(request), results, true)) return null;
        var errors = results.SelectMany(result => result.MemberNames.DefaultIfEmpty("request")
            .Select(name => (Name: JsonNamingPolicy.CamelCase.ConvertName(name),
                Message: result.ErrorMessage ?? "Недопустимое значение.")))
            .GroupBy(item => item.Name)
            .ToDictionary(group => group.Key, group => group.Select(item => item.Message).Distinct().ToArray());
        return Results.ValidationProblem(errors, title: "Проверьте введённые данные.");
    }
}
