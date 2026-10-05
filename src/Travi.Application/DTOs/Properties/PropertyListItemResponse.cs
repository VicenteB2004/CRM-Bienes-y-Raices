namespace Travi.Application.DTOs.Properties;

public class PropertyListItemResponse
{
    public Guid Id { get; set; }
    public string Code { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; }
}