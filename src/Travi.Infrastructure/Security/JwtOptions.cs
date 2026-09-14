namespace Travi.Infrastructure.Security;

public class JwtOptions
{
    public const string SectionName = "Jwt";

    public string Issuer { get; set; } = "Travi";
    public string Audience { get; set; } = "TraviApp";
    public int ExpirationMinutes { get; set; } = 60;
    public string SecretKey { get; set; } = string.Empty;
}
