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

public class ClientsTests : IDisposable
{
    private readonly TraviApiFactory _factory;

    public ClientsTests()
    {
        _factory = new TraviApiFactory();
    }

    public void Dispose()
    {
        _factory.Dispose();
    }

    [Fact]
    public async Task CreateClient_WithValidRequest_ReturnsCreatedClient()
    {
        var user = await SeedUserAsync("cliente.crear@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("cliente.crear@example.com", "Password123!");

        var request = new CreateClientRequest
        {
            FirstName = "Maria",
            LastName = "Perez",
            IdentityDocument = "1700000001",
            Phone = "0991234567",
            Email = "maria.perez@example.com",
            City = "Quito",
        };

        var response = await PostClientAsync(request, token);

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var result = await response.Content.ReadFromJsonAsync<ClientResponse>(JsonOptions);

        Assert.NotNull(result);
        Assert.NotEqual(Guid.Empty, result!.Id);
        Assert.Equal("Maria", result.FirstName);
        Assert.Equal("Perez", result.LastName);
        Assert.Equal("1700000001", result.IdentityDocument);
        Assert.Equal("0991234567", result.Phone);
        Assert.Equal("maria.perez@example.com", result.Email);
        Assert.Equal("Quito", result.City);
    }

    [Fact]
    public async Task CreateClient_WithValidRequest_PersistsClient()
    {
        var user = await SeedUserAsync("cliente.persistir@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("cliente.persistir@example.com", "Password123!");

        var request = new CreateClientRequest
        {
            FirstName = "Juan",
            LastName = "Gomez",
        };

        var response = await PostClientAsync(request, token);
        response.EnsureSuccessStatusCode();

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var client = await context.Clients.SingleAsync(c => c.FirstName == "Juan");

        Assert.Equal("Gomez", client.LastName);
        Assert.Equal(user.Id, client.CreatedByUserId);
    }

    [Fact]
    public async Task CreateClient_WithoutRequiredFields_ReturnsBadRequest()
    {
        var user = await SeedUserAsync("cliente.invalido@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("cliente.invalido@example.com", "Password123!");

        var request = new CreateClientRequest
        {
            FirstName = "",
            LastName = "",
        };

        var response = await PostClientAsync(request, token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateClient_WithoutToken_ReturnsUnauthorized()
    {
        var response = await _factory.CreateClient()
            .PostAsJsonAsync("/api/clients", new CreateClientRequest
            {
                FirstName = "Sin",
                LastName = "Token",
            });

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task CreateClient_WithInvalidToken_ReturnsUnauthorized()
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", "token-invalido");

        var response = await client.PostAsJsonAsync("/api/clients", new CreateClientRequest
        {
            FirstName = "Token",
            LastName = "Invalido",
        });

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task CreateClient_SetsAuditAndManagerToAuthenticatedUser()
    {
        var user = await SeedUserAsync("cliente.auditoria@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("cliente.auditoria@example.com", "Password123!");

        var request = new CreateClientRequest
        {
            FirstName = "Auditoria",
            LastName = "Auditoria",
        };

        var response = await PostClientAsync(request, token);
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<ClientResponse>(JsonOptions);
        Assert.NotNull(result);

        Assert.Equal(user.Id, result!.CreatedByUserId);
        Assert.Equal(user.Id, result.ManagerUserId);
        Assert.True(result.CreatedAt > DateTime.UtcNow.AddMinutes(-1));
        Assert.True(result.CreatedAt <= DateTime.UtcNow);
    }

    [Fact]
    public async Task CreateClient_AppliesDefaultValues()
    {
        var user = await SeedUserAsync("cliente.defaults@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("cliente.defaults@example.com", "Password123!");

        var request = new CreateClientRequest
        {
            FirstName = "Default",
            LastName = "Valores",
        };

        var response = await PostClientAsync(request, token);
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<ClientResponse>(JsonOptions);
        Assert.NotNull(result);

        Assert.True(result!.AllowEmail);
        Assert.Null(result.ClientType);
        Assert.Equal(ClientFunnel.Clientes, result.Funnel);
        Assert.Equal(ClientStatus.Nuevo, result.Status);
        Assert.Equal(SourcingChannel.NingunMedio, result.SourcingChannel);
    }

    [Fact]
    public async Task CreateClient_WithUnspecifiedKindBirthDate_PersistsUtc()
    {
        var user = await SeedUserAsync("cliente.birthdate@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("cliente.birthdate@example.com", "Password123!");

        var birthDate = DateTime.SpecifyKind(new DateTime(1990, 5, 20, 12, 30, 0), DateTimeKind.Unspecified);

        var request = new CreateClientRequest
        {
            FirstName = "Nacida",
            LastName = "Fecha",
            BirthDate = birthDate,
        };

        var response = await PostClientAsync(request, token);
        response.EnsureSuccessStatusCode();

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var client = await context.Clients.SingleAsync(c => c.FirstName == "Nacida");

        Assert.NotNull(client.BirthDate);
        Assert.Equal(DateTimeKind.Utc, client.BirthDate!.Value.Kind);
        Assert.Equal(birthDate, client.BirthDate.Value);
    }

    [Fact]
    public async Task CreateClient_ResponseDoesNotExposeSensitiveData()
    {
        var user = await SeedUserAsync("cliente.sensible@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("cliente.sensible@example.com", "Password123!");

        var request = new CreateClientRequest
        {
            FirstName = "Sensible",
            LastName = "Datos",
        };

        var response = await PostClientAsync(request, token);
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

    private async Task<HttpResponseMessage> PostClientAsync(CreateClientRequest request, string token)
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        return await client.PostAsJsonAsync("/api/clients", request);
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
}