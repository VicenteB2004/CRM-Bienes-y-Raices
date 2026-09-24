using System.ComponentModel.DataAnnotations;
using Travi.Domain.Enums;

namespace Travi.Application.DTOs.Clients;

public class ClientQuery
{
    [Range(1, int.MaxValue)]
    public int Page { get; set; } = 1;

    [Range(1, 100)]
    public int PageSize { get; set; } = 20;

    public string? Search { get; set; }

    public ClientStatus? Status { get; set; }
    public ClientType? ClientType { get; set; }
    public ClientFunnel? Funnel { get; set; }
}