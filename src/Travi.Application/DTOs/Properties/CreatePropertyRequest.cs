using System.ComponentModel.DataAnnotations;
using Travi.Domain.Enums;

namespace Travi.Application.DTOs.Properties;

public class CreatePropertyRequest
{
    [Required]
    [MinLength(1)]
    [MaxLength(70)]
    public string Title { get; set; } = string.Empty;

    [Required]
    [EnumDataType(typeof(PropertyType))]
    public PropertyType? PropertyType { get; set; }

    public List<BusinessType>? BusinessTypes { get; set; }

    [EnumDataType(typeof(PropertyAvailability))]
    public PropertyAvailability? Availability { get; set; }

    [EnumDataType(typeof(PropertyLabel))]
    public PropertyLabel? Label { get; set; }

    [Required]
    [EnumDataType(typeof(PhysicalStatus))]
    public PhysicalStatus? PhysicalStatus { get; set; }

    public string? Country { get; set; }
    public string? Province { get; set; }
    public string? City { get; set; }
    public string? Locality { get; set; }
    public string? Zone { get; set; }
    public string? PostalCode { get; set; }
    public string? Address { get; set; }

    [Range(-90, 90)]
    public double? Latitude { get; set; }

    [Range(-180, 180)]
    public double? Longitude { get; set; }

    public string? OfficialIdentifier { get; set; }

    public int? YearBuilt { get; set; }

    [Range(0, int.MaxValue)]
    public int? Bedrooms { get; set; }

    [Range(0, int.MaxValue)]
    public int? Bathrooms { get; set; }

    [Range(0, int.MaxValue)]
    public int? HalfBathrooms { get; set; }

    [Range(0, int.MaxValue)]
    public int? Garages { get; set; }

    [Range(0, int.MaxValue)]
    public int? Floor { get; set; }

    [Range(0, double.MaxValue)]
    public double? PrivateArea { get; set; }

    [Range(0, double.MaxValue)]
    public double? BuiltArea { get; set; }

    [Range(0, double.MaxValue)]
    public double? TotalArea { get; set; }

    [EnumDataType(typeof(AreaUnit))]
    public AreaUnit? AreaUnit { get; set; }

    public List<Guid>? FeatureIds { get; set; }
}
