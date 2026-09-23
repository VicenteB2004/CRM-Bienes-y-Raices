using Travi.Application.DTOs.Clients;
using Travi.Application.Interfaces;
using Travi.Domain.Entities;
using Travi.Domain.Enums;
using Travi.Infrastructure.Data;

namespace Travi.Infrastructure.Services;

public class ClientService : IClientService
{
    private readonly TraviDbContext _context;

    public ClientService(TraviDbContext context)
    {
        _context = context;
    }

    public async Task<ClientResponse> CreateClientAsync(Guid createdByUserId, CreateClientRequest request)
    {
        var client = new Client
        {
            Id = Guid.NewGuid(),
            FirstName = request.FirstName,
            LastName = request.LastName,
            IdentityDocument = request.IdentityDocument,
            BirthDate = request.BirthDate,
            Phone = request.Phone,
            LandlinePhone = request.LandlinePhone,
            Email = request.Email,
            AllowEmail = request.AllowEmail ?? true,
            ClientType = request.ClientType,
            Funnel = request.Funnel ?? ClientFunnel.Clientes,
            Status = request.Status ?? ClientStatus.Nuevo,
            SourcingChannel = request.SourcingChannel ?? SourcingChannel.NingunMedio,
            ReferredBy = request.ReferredBy,
            City = request.City,
            Address = request.Address,
            Observations = request.Observations,
            ManagerUserId = createdByUserId,
            CreatedByUserId = createdByUserId,
            CreatedAt = DateTime.UtcNow,
        };

        _context.Clients.Add(client);
        await _context.SaveChangesAsync();

        return MapToResponse(client);
    }

    private static ClientResponse MapToResponse(Client client)
    {
        return new ClientResponse
        {
            Id = client.Id,
            FirstName = client.FirstName,
            LastName = client.LastName,
            IdentityDocument = client.IdentityDocument,
            BirthDate = client.BirthDate,
            Phone = client.Phone,
            LandlinePhone = client.LandlinePhone,
            Email = client.Email,
            AllowEmail = client.AllowEmail,
            ClientType = client.ClientType,
            Funnel = client.Funnel,
            Status = client.Status,
            SourcingChannel = client.SourcingChannel,
            ReferredBy = client.ReferredBy,
            City = client.City,
            Address = client.Address,
            Observations = client.Observations,
            ManagerUserId = client.ManagerUserId,
            CreatedByUserId = client.CreatedByUserId,
            CreatedAt = client.CreatedAt,
        };
    }
}