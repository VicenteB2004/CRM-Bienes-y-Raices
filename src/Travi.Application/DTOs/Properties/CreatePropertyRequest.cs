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

    [Required]
    [EnumDataType(typeof(BusinessType))]
    public BusinessType? BusinessType { get; set; }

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
}