using Travi.Application.DTOs.Clients;

namespace Travi.Application.Interfaces;

public interface IClientService
{
    Task<ClientResponse> CreateClientAsync(Guid createdByUserId, CreateClientRequest request);
}