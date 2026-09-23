using System.ComponentModel.DataAnnotations;
using Travi.Domain.Enums;

namespace Travi.Application.DTOs.Clients;

public class CreateClientRequest
{
    [Required]
    public string FirstName { get; set; } = string.Empty;

    [Required]
    public string LastName { get; set; } = string.Empty;

    public string? IdentityDocument { get; set; }
    public DateTime? BirthDate { get; set; }
    public string? Phone { get; set; }
    public string? LandlinePhone { get; set; }

    [EmailAddress]
    public string? Email { get; set; }

    public bool? AllowEmail { get; set; }

    [EnumDataType(typeof(ClientType))]
    public ClientType? ClientType { get; set; }

    [EnumDataType(typeof(ClientFunnel))]
    public ClientFunnel? Funnel { get; set; }

    [EnumDataType(typeof(ClientStatus))]
    public ClientStatus? Status { get; set; }

    [EnumDataType(typeof(SourcingChannel))]
    public SourcingChannel? SourcingChannel { get; set; }

    public string? ReferredBy { get; set; }
    public string? City { get; set; }
    public string? Address { get; set; }
    public string? Observations { get; set; }
}