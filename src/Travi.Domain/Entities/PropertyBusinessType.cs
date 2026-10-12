using Travi.Domain.Enums;

namespace Travi.Domain.Entities;

public class PropertyBusinessType
{
    public Guid PropertyId { get; set; }
    public Property Property { get; set; } = default!;
    public BusinessType BusinessType { get; set; }
}