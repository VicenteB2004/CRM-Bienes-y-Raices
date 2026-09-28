using Microsoft.EntityFrameworkCore;
using Travi.Application.DTOs;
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
            BirthDate = ToUtc(request.BirthDate),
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

    public async Task<PagedResult<ClientListItemResponse>> GetClientsAsync(ClientQuery query)
    {
        var clients = _context.Clients.AsNoTracking();

        if (!string.IsNullOrWhiteSpace(query.Search))
        {
            var search = query.Search.Trim();
            clients = clients.Where(c =>
                c.FirstName.ToLower().Contains(search.ToLower()) ||
                c.LastName.ToLower().Contains(search.ToLower()) ||
                (c.Phone != null && c.Phone.ToLower().Contains(search.ToLower())) ||
                (c.LandlinePhone != null && c.LandlinePhone.ToLower().Contains(search.ToLower())) ||
                (c.Email != null && c.Email.ToLower().Contains(search.ToLower())));
        }

        if (query.Status.HasValue)
        {
            clients = clients.Where(c => c.Status == query.Status.Value);
        }

        if (query.ClientType.HasValue)
        {
            clients = clients.Where(c => c.ClientType == query.ClientType.Value);
        }

        if (query.Funnel.HasValue)
        {
            clients = clients.Where(c => c.Funnel == query.Funnel.Value);
        }

        var totalItems = await clients.CountAsync();

        var items = await clients
            .OrderBy(c => c.LastName)
            .ThenBy(c => c.FirstName)
            .ThenBy(c => c.Id)
            .Skip((query.Page - 1) * query.PageSize)
            .Take(query.PageSize)
            .Select(c => new ClientListItemResponse
            {
                Id = c.Id,
                FirstName = c.FirstName,
                LastName = c.LastName,
                ClientType = c.ClientType,
                Status = c.Status,
                Funnel = c.Funnel,
                Phone = c.Phone,
                LandlinePhone = c.LandlinePhone,
                Email = c.Email,
                AllowEmail = c.AllowEmail,
                Address = c.Address,
                ManagerUserId = c.ManagerUserId,
                CreatedAt = c.CreatedAt,
            })
            .ToListAsync();

        var totalPages = (int)Math.Ceiling(totalItems / (double)query.PageSize);

        return new PagedResult<ClientListItemResponse>
        {
            Items = items,
            Page = query.Page,
            PageSize = query.PageSize,
            TotalItems = totalItems,
            TotalPages = totalPages,
        };
    }

    public async Task<ClientResponse?> GetClientByIdAsync(Guid id)
    {
        var client = await _context.Clients
            .AsNoTracking()
            .FirstOrDefaultAsync(c => c.Id == id);

        return client is null ? null : MapToResponse(client);
    }

    public async Task<ClientResponse?> UpdateClientAsync(Guid id, UpdateClientRequest request)
    {
        var client = await _context.Clients
            .FirstOrDefaultAsync(c => c.Id == id);

        if (client is null)
        {
            return null;
        }

        client.FirstName = request.FirstName;
        client.LastName = request.LastName;
        client.IdentityDocument = request.IdentityDocument;
        client.BirthDate = ToUtc(request.BirthDate);
        client.Phone = request.Phone;
        client.LandlinePhone = request.LandlinePhone;
        client.Email = request.Email;
        client.AllowEmail = request.AllowEmail ?? client.AllowEmail;
        client.ClientType = request.ClientType;
        client.Funnel = request.Funnel ?? client.Funnel;
        client.Status = request.Status ?? client.Status;
        client.SourcingChannel = request.SourcingChannel ?? client.SourcingChannel;
        client.ReferredBy = request.ReferredBy;
        client.City = request.City;
        client.Address = request.Address;
        client.Observations = request.Observations;

        await _context.SaveChangesAsync();

        return MapToResponse(client);
    }

    public async Task<AssignManagerResult> AssignManagerAsync(Guid clientId, Guid managerUserId)
    {
        var client = await _context.Clients
            .FirstOrDefaultAsync(c => c.Id == clientId);

        if (client is null)
        {
            return new AssignManagerResult { ClientNotFound = true };
        }

        var advisorExists = await _context.Users
            .AnyAsync(u => u.Id == managerUserId);

        if (!advisorExists)
        {
            return new AssignManagerResult { AdvisorNotFound = true };
        }

        client.ManagerUserId = managerUserId;

        await _context.SaveChangesAsync();

        return new AssignManagerResult { Client = MapToResponse(client) };
    }

    private static DateTime? ToUtc(DateTime? value)
    {
        if (value is null)
        {
            return null;
        }

        return value.Value.Kind switch
        {
            DateTimeKind.Utc => value.Value,
            DateTimeKind.Local => value.Value.ToUniversalTime(),
            _ => DateTime.SpecifyKind(value.Value, DateTimeKind.Utc),
        };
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