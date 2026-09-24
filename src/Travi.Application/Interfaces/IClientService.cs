using Travi.Application.DTOs;
using Travi.Application.DTOs.Clients;

namespace Travi.Application.Interfaces;

public interface IClientService
{
    Task<ClientResponse> CreateClientAsync(Guid createdByUserId, CreateClientRequest request);

    Task<PagedResult<ClientListItemResponse>> GetClientsAsync(ClientQuery query);

    Task<ClientResponse?> GetClientByIdAsync(Guid id);

    Task<ClientResponse?> UpdateClientAsync(Guid id, UpdateClientRequest request);

    Task<AssignManagerResult> AssignManagerAsync(Guid clientId, Guid managerUserId);
}