namespace Travi.Application.DTOs.Properties;

public class PropertyResponse
{
    public Guid Id { get; set; }
    public string Code { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; }
}