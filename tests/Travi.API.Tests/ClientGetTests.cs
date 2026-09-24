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

public class ClientGetTests : IDisposable
{
    private readonly TraviApiFactory _factory;

    public ClientGetTests()
    {
        _factory = new TraviApiFactory();
    }

    public void Dispose()
    {
        _factory.Dispose();
    }

    [Fact]
    public async Task GetClient_WithExistingClient_ReturnsOk()
    {
        var user = await SeedUserAsync("get.existente@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("get.existente@example.com", "Password123!");
        var client = await SeedClientAsync("Consulta", "Uno");

        var response = await GetClientAsync(client.Id.ToString(), token);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task GetClient_WithExistingClient_ReturnsCorrectData()
    {
        var user = await SeedUserAsync("get.datos@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("get.datos@example.com", "Password123!");
        var client = await SeedClientAsync(
            "Maria",
            "Perez",
            identityDocument: "1700000001",
            phone: "0991234567",
            email: "maria.get@example.com",
            status: ClientStatus.EnProceso,
            clientType: ClientType.Comprador,
            funnel: ClientFunnel.EmbudoCaptacion);

        var response = await GetClientAsync(client.Id.ToString(), token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<ClientResponse>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(client.Id, result!.Id);
        Assert.Equal("Maria", result.FirstName);
        Assert.Equal("Perez", result.LastName);
        Assert.Equal("1700000001", result.IdentityDocument);
        Assert.Equal("0991234567", result.Phone);
        Assert.Equal("maria.get@example.com", result.Email);
        Assert.Equal(ClientStatus.EnProceso, result.Status);
        Assert.Equal(ClientType.Comprador, result.ClientType);
        Assert.Equal(ClientFunnel.EmbudoCaptacion, result.Funnel);
    }

    [Fact]
    public async Task GetClient_WithNonExistingClient_ReturnsNotFound()
    {
        var user = await SeedUserAsync("get.inexistente@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("get.inexistente@example.com", "Password123!");

        var response = await GetClientAsync(Guid.NewGuid().ToString(), token);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task GetClient_WithInvalidGuid_ReturnsBadRequest()
    {
        var user = await SeedUserAsync("get.guidinvalido@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("get.guidinvalido@example.com", "Password123!");

        var response = await GetClientAsync("abc", token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task GetClient_WithoutToken_ReturnsUnauthorized()
    {
        var client = await SeedClientAsync("Sin", "Token");

        var response = await _factory.CreateClient().GetAsync($"/api/clients/{client.Id}");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task GetClient_WithInvalidToken_ReturnsUnauthorized()
    {
        var client = await SeedClientAsync("Token", "Invalido");
        var httpClient = _factory.CreateClient();
        httpClient.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", "token-invalido");

        var response = await httpClient.GetAsync($"/api/clients/{client.Id}");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task GetClient_DoesNotExposeSensitiveData()
    {
        var user = await SeedUserAsync("get.sensible@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("get.sensible@example.com", "Password123!");
        var client = await SeedClientAsync("Sensible", "Datos");

        var response = await GetClientAsync(client.Id.ToString(), token);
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

    private async Task<HttpResponseMessage> GetClientAsync(string id, string token)
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        return await client.GetAsync($"/api/clients/{id}");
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
        string? identityDocument = null,
        string? phone = null,
        string? email = null,
        ClientStatus? status = null,
        ClientType? clientType = null,
        ClientFunnel? funnel = null)
    {
        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();

        var client = new Client
        {
            Id = Guid.NewGuid(),
            FirstName = firstName,
            LastName = lastName,
            IdentityDocument = identityDocument,
            Phone = phone,
            Email = email,
            Status = status ?? ClientStatus.Nuevo,
            ClientType = clientType,
            Funnel = funnel ?? ClientFunnel.Clientes,
            ManagerUserId = Guid.NewGuid(),
            CreatedByUserId = Guid.NewGuid(),
            CreatedAt = DateTime.UtcNow,
        };

        context.Clients.Add(client);
        await context.SaveChangesAsync();

        return client;
    }
}