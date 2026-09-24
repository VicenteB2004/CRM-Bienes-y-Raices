using Travi.Domain.Enums;

namespace Travi.Application.DTOs.Clients;

public class ClientListItemResponse
{
    public Guid Id { get; set; }
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public ClientType? ClientType { get; set; }
    public ClientStatus Status { get; set; }
    public ClientFunnel Funnel { get; set; }
    public string? Phone { get; set; }
    public string? LandlinePhone { get; set; }
    public string? Email { get; set; }
    public bool AllowEmail { get; set; }
    public string? Address { get; set; }
    public Guid ManagerUserId { get; set; }
    public DateTime CreatedAt { get; set; }
}