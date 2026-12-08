using System.ComponentModel.DataAnnotations;

namespace HanYuKaoShi.Api.Sessions;

public sealed class AuthSessionOptions
{
    [Range(1, 60)]
    public int AccessMinutes { get; set; } = 15;

    [Range(1, 90)]
    public int LifetimeDays { get; set; } = 30;
}
