namespace HanYuKaoShi.Api.Sessions;

public sealed class AuthSession
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string AccessTokenHash { get; set; } = "";
    public DateTime CreatedAt { get; set; }
    public DateTime AccessExpiresAt { get; set; }
    public DateTime ExpiresAt { get; set; }
    public DateTime? RevokedAt { get; set; }
}
