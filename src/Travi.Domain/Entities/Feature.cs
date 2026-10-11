using Travi.Domain.Enums;

namespace Travi.Domain.Entities;

public class Feature
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public FeatureCategory Category { get; set; }
    public ICollection<PropertyFeature> PropertyFeatures { get; set; } = new List<PropertyFeature>();
}
