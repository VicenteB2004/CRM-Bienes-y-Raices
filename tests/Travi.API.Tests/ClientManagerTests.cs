using System.Net;
using System.Net.Http.Json;
using System.Text;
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

public class ClientManagerTests : IDisposable
{
    private readonly TraviApiFactory _factory;

    public ClientManagerTests()
    {
        _factory = new TraviApiFactory();
    }

    public void Dispose()
    {
        _factory.Dispose();
    }

    [Fact]
    public async Task AssignManager_AuthenticatedUserAssignsClient_ReturnsOk()
    {
        var user = await SeedUserAsync("manager.autenticado@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("manager.autenticado@example.com", "Password123!");
        var advisor = await SeedUserAsync("manager.asesor@example.com", "Password123!", role: UserRole.Advisor);
        var client = await SeedClientAsync("Asigna", "Uno");

        var response = await AssignManagerAsync(client.Id.ToString(), BuildJson(advisor.Id), token);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task AssignManager_WithExistingClient_ReturnsOk()
    {
        var user = await SeedUserAsync("manager.cliente@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("manager.cliente@example.com", "Password123!");
        var advisor = await SeedUserAsync("manager.cliente.asesor@example.com", "Password123!", role: UserRole.Advisor);
        var client = await SeedClientAsync("Existente", "Cliente");

        var response = await AssignManagerAsync(client.Id.ToString(), BuildJson(advisor.Id), token);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task AssignManager_UpdatesManagerUserId()
    {
        var user = await SeedUserAsync("manager.actualiza@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("manager.actualiza@example.com", "Password123!");
        var advisor = await SeedUserAsync("manager.actualiza.asesor@example.com", "Password123!", role: UserRole.Advisor);
        var client = await SeedClientAsync("Actualiza", "Manager");

        var response = await AssignManagerAsync(client.Id.ToString(), BuildJson(advisor.Id), token);
        response.EnsureSuccessStatusCode();

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var updated = await context.Clients.SingleAsync(c => c.Id == client.Id);

        Assert.Equal(advisor.Id, updated.ManagerUserId);
    }

    [Fact]
    public async Task AssignManager_AssignedAdvisorMatchesRequestedUser()
    {
        var user = await SeedUserAsync("manager.corresponde@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("manager.corresponde@example.com", "Password123!");
        var advisor = await SeedUserAsync("manager.corresponde.asesor@example.com", "Password123!", role: UserRole.Advisor);
        var client = await SeedClientAsync("Corresponde", "Asesor");

        var response = await AssignManagerAsync(client.Id.ToString(), BuildJson(advisor.Id), token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<ClientResponse>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(advisor.Id, result!.ManagerUserId);
    }

    [Fact]
    public async Task AssignManager_WithNonExistingClient_ReturnsNotFound()
    {
        var user = await SeedUserAsync("manager.sincliente@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("manager.sincliente@example.com", "Password123!");
        var advisor = await SeedUserAsync("manager.sincliente.asesor@example.com", "Password123!", role: UserRole.Advisor);

        var response = await AssignManagerAsync(Guid.NewGuid().ToString(), BuildJson(advisor.Id), token);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task AssignManager_WithNonExistingAdvisor_ReturnsBadRequest()
    {
        var user = await SeedUserAsync("manager.sinasesor@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("manager.sinasesor@example.com", "Password123!");
        var client = await SeedClientAsync("Sin", "Asesor");

        var response = await AssignManagerAsync(client.Id.ToString(), BuildJson(Guid.NewGuid()), token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task AssignManager_WithInvalidClientGuid_ReturnsBadRequest()
    {
        var user = await SeedUserAsync("manager.guidinvalido@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("manager.guidinvalido@example.com", "Password123!");
        var advisor = await SeedUserAsync("manager.guidinvalido.asesor@example.com", "Password123!", role: UserRole.Advisor);

        var response = await AssignManagerAsync("abc", BuildJson(advisor.Id), token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task AssignManager_WithInvalidManagerUserId_ReturnsBadRequest()
    {
        var user = await SeedUserAsync("manager.managerinvalido@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("manager.managerinvalido@example.com", "Password123!");
        var client = await SeedClientAsync("Manager", "Invalido");

        var response = await AssignManagerAsync(client.Id.ToString(), "{\"managerUserId\":\"invalido\"}", token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task AssignManager_WithInvalidRequest_ReturnsBadRequest()
    {
        var user = await SeedUserAsync("manager.requestinvalido@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("manager.requestinvalido@example.com", "Password123!");
        var client = await SeedClientAsync("Request", "Invalido");

        var response = await AssignManagerAsync(client.Id.ToString(), "{}", token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task AssignManager_WithoutToken_ReturnsUnauthorized()
    {
        var advisor = await SeedUserAsync("manager.sintoken.asesor@example.com", "Password123!", role: UserRole.Advisor);
        var client = await SeedClientAsync("Sin", "Token");

        var response = await AssignManagerAsync(client.Id.ToString(), BuildJson(advisor.Id));

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task AssignManager_WithInvalidToken_ReturnsUnauthorized()
    {
        var advisor = await SeedUserAsync("manager.tokeninvalido.asesor@example.com", "Password123!", role: UserRole.Advisor);
        var client = await SeedClientAsync("Token", "Invalido");

        var response = await AssignManagerAsync(client.Id.ToString(), BuildJson(advisor.Id), "token-invalido");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task AssignManager_OtherFieldsRemainUnchanged()
    {
        var user = await SeedUserAsync("manager.invariante@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("manager.invariante@example.com", "Password123!");
        var advisor = await SeedUserAsync("manager.invariante.asesor@example.com", "Password123!", role: UserRole.Advisor);

        var createdAt = DateTime.UtcNow.AddDays(-5);
        var createdByUserId = Guid.NewGuid();
        var originalManagerUserId = Guid.NewGuid();

        var client = await SeedClientAsync(
            "Antes",
            "Invitado",
            managerUserId: originalManagerUserId,
            createdByUserId: createdByUserId,
            createdAt: createdAt,
            identityDocument: "1711111111",
            phone: "0991111111",
            landlinePhone: "022222222",
            email: "invariante@example.com",
            allowEmail: false,
            clientType: ClientType.Comprador,
            funnel: ClientFunnel.EmbudoVentas,
            status: ClientStatus.EnProceso,
            sourcingChannel: SourcingChannel.Facebook,
            referredBy: "Referido",
            city: "Quito",
            address: "Av. Invariante 456",
            observations: "Observaciones");

        var response = await AssignManagerAsync(client.Id.ToString(), BuildJson(advisor.Id), token);
        response.EnsureSuccessStatusCode();

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var updated = await context.Clients.SingleAsync(c => c.Id == client.Id);

        Assert.Equal(client.Id, updated.Id);
        Assert.Equal("Antes", updated.FirstName);
        Assert.Equal("Invitado", updated.LastName);
        Assert.Equal("1711111111", updated.IdentityDocument);
        Assert.Null(updated.BirthDate);
        Assert.Equal("0991111111", updated.Phone);
        Assert.Equal("022222222", updated.LandlinePhone);
        Assert.Equal("invariante@example.com", updated.Email);
        Assert.False(updated.AllowEmail);
        Assert.Equal(ClientType.Comprador, updated.ClientType);
        Assert.Equal(ClientFunnel.EmbudoVentas, updated.Funnel);
        Assert.Equal(ClientStatus.EnProceso, updated.Status);
        Assert.Equal(SourcingChannel.Facebook, updated.SourcingChannel);
        Assert.Equal("Referido", updated.ReferredBy);
        Assert.Equal("Quito", updated.City);
        Assert.Equal("Av. Invariante 456", updated.Address);
        Assert.Equal("Observaciones", updated.Observations);
        Assert.Equal(createdAt, updated.CreatedAt);
        Assert.Equal(createdByUserId, updated.CreatedByUserId);
        Assert.Equal(advisor.Id, updated.ManagerUserId);
    }

    [Fact]
    public async Task AssignManager_DoesNotExposeSensitiveData()
    {
        var user = await SeedUserAsync("manager.sensible@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("manager.sensible@example.com", "Password123!");
        var advisor = await SeedUserAsync("manager.sensible.asesor@example.com", "Password123!", role: UserRole.Advisor);
        var client = await SeedClientAsync("Sensible", "Datos");

        var response = await AssignManagerAsync(client.Id.ToString(), BuildJson(advisor.Id), token);
        response.EnsureSuccessStatusCode();
        var body = await response.Content.ReadAsStringAsync();

        Assert.DoesNotContain("password", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("passwordHash", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("secret", body, StringComparison.OrdinalIgnoreCase);
    }

    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true,
        Converters = { new JsonStringEnumConverter() },
    };

    private static string BuildJson(Guid managerUserId)
    {
        return $"{{\"managerUserId\":\"{managerUserId}\"}}";
    }

    private async Task<HttpResponseMessage> AssignManagerAsync(string clientId, string json, string? token = null)
    {
        var client = _factory.CreateClient();

        if (token is not null)
        {
            client.DefaultRequestHeaders.Authorization =
                new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        }

        var content = new StringContent(json, Encoding.UTF8, "application/json");

        return await client.PutAsync($"/api/clients/{clientId}/manager", content);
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
        string? identityDocument = null,
        string? phone = null,
        string? landlinePhone = null,
        string? email = null,
        bool? allowEmail = null,
        ClientType? clientType = null,
        ClientFunnel? funnel = null,
        ClientStatus? status = null,
        SourcingChannel? sourcingChannel = null,
        string? referredBy = null,
        string? city = null,
        string? address = null,
        string? observations = null)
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
            IdentityDocument = identityDocument,
            Phone = phone,
            LandlinePhone = landlinePhone,
            Email = email,
            AllowEmail = allowEmail ?? true,
            ClientType = clientType,
            Funnel = funnel ?? ClientFunnel.Clientes,
            Status = status ?? ClientStatus.Nuevo,
            SourcingChannel = sourcingChannel ?? SourcingChannel.NingunMedio,
            ReferredBy = referredBy,
            City = city,
            Address = address,
            Observations = observations,
        };

        context.Clients.Add(client);
        await context.SaveChangesAsync();

        return client;
    }
}