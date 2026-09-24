using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Travi.Application.DTOs.Auth;
using Travi.Application.DTOs.Clients;
using Travi.Domain.Entities;
using Travi.Domain.Enums;
using Travi.Infrastructure.Data;
using Travi.Infrastructure.Security;

namespace Travi.API.Tests;

public class ClientUpdateTests : IDisposable
{
    private readonly TraviApiFactory _factory;

    public ClientUpdateTests()
    {
        _factory = new TraviApiFactory();
    }

    public void Dispose()
    {
        _factory.Dispose();
    }

    [Fact]
    public async Task UpdateClient_WithExistingClient_ReturnsOk()
    {
        var user = await SeedUserAsync("update.existente@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("update.existente@example.com", "Password123!");
        var client = await SeedClientAsync("Original", "Cliente");

        var response = await PutClientAsync(client.Id, BuildValidRequest(), token);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task UpdateClient_ModifiesDataCorrectly()
    {
        var user = await SeedUserAsync("update.datos@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("update.datos@example.com", "Password123!");
        var client = await SeedClientAsync("Original", "Cliente");

        var request = new UpdateClientRequest
        {
            FirstName = "Actualizado",
            LastName = "Modificado",
            IdentityDocument = "1700999999",
            Phone = "0987771111",
            Email = "actualizado@example.com",
            AllowEmail = false,
            ClientType = ClientType.Vendedor,
            Funnel = ClientFunnel.EmbudoVentas,
            Status = ClientStatus.EnProceso,
            SourcingChannel = SourcingChannel.Facebook,
            City = "Guayaquil",
            Address = "Av. Principal 123",
        };

        var response = await PutClientAsync(client.Id, request, token);
        response.EnsureSuccessStatusCode();

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var updated = await context.Clients.SingleAsync(c => c.Id == client.Id);

        Assert.Equal("Actualizado", updated.FirstName);
        Assert.Equal("Modificado", updated.LastName);
        Assert.Equal("1700999999", updated.IdentityDocument);
        Assert.Equal("0987771111", updated.Phone);
        Assert.Equal("actualizado@example.com", updated.Email);
        Assert.False(updated.AllowEmail);
        Assert.Equal(ClientType.Vendedor, updated.ClientType);
        Assert.Equal(ClientFunnel.EmbudoVentas, updated.Funnel);
        Assert.Equal(ClientStatus.EnProceso, updated.Status);
        Assert.Equal(SourcingChannel.Facebook, updated.SourcingChannel);
        Assert.Equal("Guayaquil", updated.City);
        Assert.Equal("Av. Principal 123", updated.Address);
    }

    [Fact]
    public async Task UpdateClient_ResponseContainsUpdatedValues()
    {
        var user = await SeedUserAsync("update.respuesta@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("update.respuesta@example.com", "Password123!");
        var client = await SeedClientAsync("Original", "Cliente");

        var request = new UpdateClientRequest
        {
            FirstName = "NuevoNombre",
            LastName = "NuevoApellido",
            Status = ClientStatus.Recuperado,
        };

        var response = await PutClientAsync(client.Id, request, token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<ClientResponse>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(client.Id, result!.Id);
        Assert.Equal("NuevoNombre", result.FirstName);
        Assert.Equal("NuevoApellido", result.LastName);
        Assert.Equal(ClientStatus.Recuperado, result.Status);
    }

    [Fact]
    public async Task UpdateClient_WithNonExistingClient_ReturnsNotFound()
    {
        var user = await SeedUserAsync("update.inexistente@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("update.inexistente@example.com", "Password123!");

        var response = await PutClientAsync(Guid.NewGuid(), BuildValidRequest(), token);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task UpdateClient_WithInvalidGuid_ReturnsBadRequest()
    {
        var user = await SeedUserAsync("update.guidinvalido@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("update.guidinvalido@example.com", "Password123!");

        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        var response = await client.PutAsJsonAsync("/api/clients/abc", BuildValidRequest());

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task UpdateClient_WithInvalidRequest_ReturnsBadRequest()
    {
        var user = await SeedUserAsync("update.invalido@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("update.invalido@example.com", "Password123!");
        var client = await SeedClientAsync("Invalido", "Request");

        var request = new UpdateClientRequest
        {
            FirstName = "",
            LastName = "",
        };

        var response = await PutClientAsync(client.Id, request, token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task UpdateClient_WithoutToken_ReturnsUnauthorized()
    {
        var client = await SeedClientAsync("Sin", "Token");

        var response = await _factory.CreateClient()
            .PutAsJsonAsync($"/api/clients/{client.Id}", BuildValidRequest());

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task UpdateClient_WithInvalidToken_ReturnsUnauthorized()
    {
        var client = await SeedClientAsync("Token", "Invalido");
        var httpClient = _factory.CreateClient();
        httpClient.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", "token-invalido");

        var response = await httpClient.PutAsJsonAsync($"/api/clients/{client.Id}", BuildValidRequest());

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task UpdateClient_ManagerUserIdRemainsUnchanged()
    {
        var user = await SeedUserAsync("update.manager@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("update.manager@example.com", "Password123!");
        var client = await SeedClientAsync("Manager", "Protegido", managerUserId: user.Id);

        var request = BuildValidRequest();
        request.FirstName = "ManagerNuevo";

        var response = await PutClientAsync(client.Id, request, token);
        response.EnsureSuccessStatusCode();

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var updated = await context.Clients.SingleAsync(c => c.Id == client.Id);

        Assert.Equal(user.Id, updated.ManagerUserId);
    }

    [Fact]
    public async Task UpdateClient_CreatedAtRemainsUnchanged()
    {
        var user = await SeedUserAsync("update.createdat@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("update.createdat@example.com", "Password123!");
        var createdAt = DateTime.UtcNow.AddDays(-5);
        var client = await SeedClientAsync("CreatedAt", "Protegido", createdAt: createdAt);

        var response = await PutClientAsync(client.Id, BuildValidRequest(), token);
        response.EnsureSuccessStatusCode();

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var updated = await context.Clients.SingleAsync(c => c.Id == client.Id);

        Assert.Equal(createdAt, updated.CreatedAt);
    }

    [Fact]
    public async Task UpdateClient_CreatedByUserIdRemainsUnchanged()
    {
        var user = await SeedUserAsync("update.createdby@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("update.createdby@example.com", "Password123!");
        var createdBy = Guid.NewGuid();
        var client = await SeedClientAsync("CreatedBy", "Protegido", createdByUserId: createdBy);

        var response = await PutClientAsync(client.Id, BuildValidRequest(), token);
        response.EnsureSuccessStatusCode();

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var updated = await context.Clients.SingleAsync(c => c.Id == client.Id);

        Assert.Equal(createdBy, updated.CreatedByUserId);
    }

    [Fact]
    public async Task UpdateClient_IdRemainsUnchanged()
    {
        var user = await SeedUserAsync("update.id@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("update.id@example.com", "Password123!");
        var client = await SeedClientAsync("Id", "Protegido");

        var response = await PutClientAsync(client.Id, BuildValidRequest(), token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<ClientResponse>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(client.Id, result!.Id);
    }

    [Fact]
    public async Task UpdateClient_DoesNotExposeSensitiveData()
    {
        var user = await SeedUserAsync("update.sensible@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("update.sensible@example.com", "Password123!");
        var client = await SeedClientAsync("Sensible", "Datos");

        var response = await PutClientAsync(client.Id, BuildValidRequest(), token);
        response.EnsureSuccessStatusCode();
        var body = await response.Content.ReadAsStringAsync();

        Assert.DoesNotContain("password", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("passwordHash", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("secret", body, StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public async Task UpdateClient_WhenOptionalFieldsNotSent_PreservesExistingValues()
    {
        var user = await SeedUserAsync("update.parcial@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("update.parcial@example.com", "Password123!");
        var client = await SeedClientAsync(
            "Original",
            "Cliente",
            allowEmail: false,
            funnel: ClientFunnel.EmbudoVentas,
            status: ClientStatus.EnProceso,
            sourcingChannel: SourcingChannel.Facebook);

        var request = new UpdateClientRequest
        {
            FirstName = "NuevoNombre",
            LastName = "NuevoApellido",
        };

        var response = await PutClientAsync(client.Id, request, token);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var updated = await context.Clients.SingleAsync(c => c.Id == client.Id);

        Assert.Equal("NuevoNombre", updated.FirstName);
        Assert.Equal("NuevoApellido", updated.LastName);
        Assert.False(updated.AllowEmail);
        Assert.Equal(ClientFunnel.EmbudoVentas, updated.Funnel);
        Assert.Equal(ClientStatus.EnProceso, updated.Status);
        Assert.Equal(SourcingChannel.Facebook, updated.SourcingChannel);
    }

    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true,
        Converters = { new JsonStringEnumConverter() },
    };

    private static UpdateClientRequest BuildValidRequest()
    {
        return new UpdateClientRequest
        {
            FirstName = "Nombre",
            LastName = "Apellido",
        };
    }

    private async Task<HttpResponseMessage> PutClientAsync(Guid id, UpdateClientRequest request, string token)
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        return await client.PutAsJsonAsync($"/api/clients/{id}", request);
    }

    private async Task<string> LoginAndGetTokenAsync(string email, string password)
    {
        var response = await _factory.CreateClient().PostAsJsonAsync(
            "/api/auth/login",
            new LoginRequest
            {
                Email = email,
                Password = password,
            });

        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<LoginResponse>();
        return result!.Token;
    }

    private async Task<User> SeedUserAsync(string email, string password, bool isActive = true, UserRole role = UserRole.Admin)
    {
        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var passwordService = scope.ServiceProvider.GetRequiredService<PasswordService>();

        var user = new User
        {
            Id = Guid.NewGuid(),
            FirstName = "Usuario",
            LastName = "Prueba",
            Email = email,
            IsActive = isActive,
            Role = role,
        };
        user.PasswordHash = passwordService.HashPassword(user, password);

        context.Users.Add(user);
        await context.SaveChangesAsync();

        return user;
    }

    private async Task<Client> SeedClientAsync(
        string firstName,
        string lastName,
        Guid? managerUserId = null,
        Guid? createdByUserId = null,
        DateTime? createdAt = null,
        bool? allowEmail = null,
        ClientFunnel? funnel = null,
        ClientStatus? status = null,
        SourcingChannel? sourcingChannel = null)
    {
        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();

        var client = new Client
        {
            Id = Guid.NewGuid(),
            FirstName = firstName,
            LastName = lastName,
            ManagerUserId = managerUserId ?? Guid.NewGuid(),
            CreatedByUserId = createdByUserId ?? Guid.NewGuid(),
            CreatedAt = createdAt ?? DateTime.UtcNow,
            AllowEmail = allowEmail ?? true,
            Funnel = funnel ?? ClientFunnel.Clientes,
            Status = status ?? ClientStatus.Nuevo,
            SourcingChannel = sourcingChannel ?? SourcingChannel.NingunMedio,
        };

        context.Clients.Add(client);
        await context.SaveChangesAsync();

        return client;
    }
}