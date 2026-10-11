using Travi.Domain.Enums;

namespace Travi.Application.DTOs.Properties;

public class FeatureResponse
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public FeatureCategory Category { get; set; }
}
