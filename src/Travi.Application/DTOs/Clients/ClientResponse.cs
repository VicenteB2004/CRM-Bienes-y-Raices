using Travi.Domain.Enums;

namespace Travi.Application.DTOs.Clients;

public class ClientResponse
{
    public Guid Id { get; set; }
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string? IdentityDocument { get; set; }
    public DateTime? BirthDate { get; set; }
    public string? Phone { get; set; }
    public string? LandlinePhone { get; set; }
    public string? Email { get; set; }
    public bool AllowEmail { get; set; }
    public ClientType? ClientType { get; set; }
    public ClientFunnel Funnel { get; set; }
    public ClientStatus Status { get; set; }
    public SourcingChannel SourcingChannel { get; set; }
    public string? ReferredBy { get; set; }
    public string? City { get; set; }
    public string? Address { get; set; }
    public string? Observations { get; set; }
    public Guid ManagerUserId { get; set; }
    public Guid CreatedByUserId { get; set; }
    public DateTime CreatedAt { get; set; }
}