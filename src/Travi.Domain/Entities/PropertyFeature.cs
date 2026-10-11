namespace Travi.Domain.Entities;

public class PropertyFeature
{
    public Guid PropertyId { get; set; }
    public Property Property { get; set; } = default!;

    public Guid FeatureId { get; set; }
    public Feature Feature { get; set; } = default!;
}
