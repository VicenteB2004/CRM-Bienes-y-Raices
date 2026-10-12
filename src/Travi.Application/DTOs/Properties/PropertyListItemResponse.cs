using Travi.Domain.Enums;

namespace Travi.Application.DTOs.Properties;

public class PropertyListItemResponse
{
    public Guid Id { get; set; }
    public string Code { get; set; } = string.Empty;
    public string Title { get; set; } = string.Empty;
    public PropertyType PropertyType { get; set; }
    public List<BusinessType> BusinessTypes { get; set; } = new();
    public PropertyAvailability Availability { get; set; }
    public PropertyLabel Label { get; set; }
    public PhysicalStatus PhysicalStatus { get; set; }
    public string? Country { get; set; }
    public string? Province { get; set; }
    public string? City { get; set; }
    public string? Locality { get; set; }
    public string? Zone { get; set; }
    public string? PostalCode { get; set; }
    public string? Address { get; set; }
    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
    public string? OfficialIdentifier { get; set; }
    public int? YearBuilt { get; set; }
    public int? Bedrooms { get; set; }
    public int? Bathrooms { get; set; }
    public int? HalfBathrooms { get; set; }
    public int? Garages { get; set; }
    public int? Floor { get; set; }
    public double? PrivateArea { get; set; }
    public double? BuiltArea { get; set; }
    public double? TotalArea { get; set; }
    public AreaUnit? AreaUnit { get; set; }
    public List<FeatureResponse> Features { get; set; } = new();
    public DateTime CreatedAt { get; set; }
}