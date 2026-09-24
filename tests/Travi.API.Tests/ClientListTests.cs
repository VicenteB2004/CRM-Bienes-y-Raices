using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Travi.Application.DTOs.Auth;
using Travi.Application.DTOs;
using Travi.Application.DTOs.Clients;
using Travi.Domain.Entities;
using Travi.Domain.Enums;
using Travi.Infrastructure.Data;
using Travi.Infrastructure.Security;

namespace Travi.API.Tests;

public class ClientListTests : IDisposable
{
    private readonly TraviApiFactory _factory;

    public ClientListTests()
    {
        _factory = new TraviApiFactory();
    }

    public void Dispose()
    {
        _factory.Dispose();
    }

    [Fact]
    public async Task GetClients_AsAuthenticatedUser_ReturnsOk()
    {
        await SeedUserAsync("lista.autenticado@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.autenticado@example.com", "Password123!");

        var response = await GetClientsAsync("", token);

        response.EnsureSuccessStatusCode();
    }

    [Fact]
    public async Task GetClients_WithoutToken_ReturnsUnauthorized()
    {
        var response = await _factory.CreateClient().GetAsync("/api/clients");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task GetClients_WithInvalidToken_ReturnsUnauthorized()
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", "token-invalido");

        var response = await client.GetAsync("/api/clients");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task GetClients_ReturnsPublicDto()
    {
        await SeedUserAsync("lista.dto@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.dto@example.com", "Password123!");
        await SeedClientAsync("Dto", "Cliente", status: ClientStatus.EnProceso);

        var response = await GetClientsAsync("", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.IsType<ClientListItemResponse>(result!.Items.Single());
    }

    [Fact]
    public async Task GetClients_DoesNotExposeSensitiveData()
    {
        await SeedUserAsync("lista.sensible@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.sensible@example.com", "Password123!");
        await SeedClientAsync("Sensible", "Datos");

        var response = await GetClientsAsync("", token);
        response.EnsureSuccessStatusCode();
        var body = await response.Content.ReadAsStringAsync();

        Assert.DoesNotContain("password", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("passwordHash", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("secret", body, StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public async Task GetClients_ReturnsExistingClients()
    {
        await SeedUserAsync("lista.existentes@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.existentes@example.com", "Password123!");
        await SeedClientAsync("Ana", "Torres");
        await SeedClientAsync("Luis", "Paredes");
        await SeedClientAsync("Sofia", "Mena");

        var response = await GetClientsAsync("", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(3, result!.TotalItems);
        Assert.Equal(3, result.Items.Count);
        Assert.Equal("Mena", result.Items[0].LastName);
        Assert.Equal("Paredes", result.Items[1].LastName);
        Assert.Equal("Torres", result.Items[2].LastName);
    }

    [Fact]
    public async Task GetClients_Pagination_Works()
    {
        await SeedUserAsync("lista.paginacion@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.paginacion@example.com", "Password123!");
        for (var i = 1; i <= 5; i++)
        {
            await SeedClientAsync($"Cliente{i}", $"Apellido{i}");
        }

        var response = await GetClientsAsync("?page=2&pageSize=2", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(2, result!.Page);
        Assert.Equal(2, result.PageSize);
        Assert.Equal(5, result.TotalItems);
        Assert.Equal(3, result.TotalPages);
        Assert.Equal(2, result.Items.Count);
    }

    [Fact]
    public async Task GetClients_ReturnsCorrectTotalRecords()
    {
        await SeedUserAsync("lista.total@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.total@example.com", "Password123!");
        for (var i = 1; i <= 4; i++)
        {
            await SeedClientAsync($"Total{i}", $"Registro{i}");
        }

        var response = await GetClientsAsync("?pageSize=10", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(4, result!.TotalItems);
        Assert.Equal(1, result.TotalPages);
        Assert.Equal(4, result.Items.Count);
    }

    [Fact]
    public async Task GetClients_SearchByFirstName_Works()
    {
        await SeedUserAsync("lista.busqueda@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.busqueda@example.com", "Password123!");
        await SeedClientAsync("Juan", "Perez");
        await SeedClientAsync("Maria", "Lopez");

        var response = await GetClientsAsync("?search=juan", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(1, result!.TotalItems);
        Assert.Equal("Juan", result.Items.Single().FirstName);
    }

    [Fact]
    public async Task GetClients_SearchByLastName_Works()
    {
        await SeedUserAsync("lista.busquedaapellido@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.busquedaapellido@example.com", "Password123!");
        await SeedClientAsync("Ana", "Sanchez");
        await SeedClientAsync("Pedro", "Garcia");

        var response = await GetClientsAsync("?search=Sanchez", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(1, result!.TotalItems);
        Assert.Equal("Sanchez", result.Items.Single().LastName);
    }

    [Fact]
    public async Task GetClients_SearchByPhone_Works()
    {
        await SeedUserAsync("lista.buscontacto@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.buscontacto@example.com", "Password123!");
        await SeedClientAsync("Carlos", "Vega", phone: "0991234567");
        await SeedClientAsync("Lucia", "Rios");

        var response = await GetClientsAsync("?search=099123", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(1, result!.TotalItems);
        Assert.Equal("Vega", result.Items.Single().LastName);
    }

    [Fact]
    public async Task GetClients_FilterByStatus_Works()
    {
        await SeedUserAsync("lista.filtrostatus@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.filtrostatus@example.com", "Password123!");
        await SeedClientAsync("Estado", "Nuevo", status: ClientStatus.Nuevo);
        await SeedClientAsync("Estado", "Proceso", status: ClientStatus.EnProceso);
        await SeedClientAsync("Estado", "Convertido", status: ClientStatus.Convertido);

        var response = await GetClientsAsync("?status=EnProceso", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(1, result!.TotalItems);
        Assert.Equal(ClientStatus.EnProceso, result.Items.Single().Status);
    }

    [Fact]
    public async Task GetClients_WithoutStatusFilter_ReturnsAllStatuses()
    {
        await SeedUserAsync("lista.todosstatus@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.todosstatus@example.com", "Password123!");
        await SeedClientAsync("Multi", "A", status: ClientStatus.Nuevo);
        await SeedClientAsync("Multi", "B", status: ClientStatus.Convertido);

        var response = await GetClientsAsync("", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(2, result!.TotalItems);
    }

    [Fact]
    public async Task GetClients_FilterByClientType_Works()
    {
        await SeedUserAsync("lista.filtrotipo@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.filtrotipo@example.com", "Password123!");
        await SeedClientAsync("Tipo", "Comprador", clientType: ClientType.Comprador);
        await SeedClientAsync("Tipo", "Vendedor", clientType: ClientType.Vendedor);

        var response = await GetClientsAsync("?clientType=Comprador", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(1, result!.TotalItems);
        Assert.Equal(ClientType.Comprador, result.Items.Single().ClientType);
    }

    [Fact]
    public async Task GetClients_FilterByFunnel_Works()
    {
        await SeedUserAsync("lista.filtrofunnel@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.filtrofunnel@example.com", "Password123!");
        await SeedClientAsync("Embudo", "Clientes", funnel: ClientFunnel.Clientes);
        await SeedClientAsync("Embudo", "Captacion", funnel: ClientFunnel.EmbudoCaptacion);

        var response = await GetClientsAsync("?funnel=EmbudoCaptacion", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(1, result!.TotalItems);
        Assert.Equal(ClientFunnel.EmbudoCaptacion, result.Items.Single().Funnel);
    }

    [Fact]
    public async Task GetClients_CombinesSearchFilterAndPagination()
    {
        await SeedUserAsync("lista.combinado@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.combinado@example.com", "Password123!");
        await SeedClientAsync("Rodrigo", "Cordero", status: ClientStatus.EnProceso);
        await SeedClientAsync("Rodrigo", "Villalba", status: ClientStatus.EnProceso);
        await SeedClientAsync("Rodrigo", "Cordero", status: ClientStatus.Convertido);
        await SeedClientAsync("Andres", "Cordero", status: ClientStatus.EnProceso);

        var response = await GetClientsAsync("?search=Cordero&status=EnProceso&page=1&pageSize=1", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(2, result!.TotalItems);
        Assert.Equal(2, result.TotalPages);
        Assert.Equal(1, result.Items.Count);
        Assert.Equal("Andres", result.Items[0].FirstName);
        Assert.Equal("Cordero", result.Items[0].LastName);
        Assert.Equal(ClientStatus.EnProceso, result.Items[0].Status);
    }

    [Theory]
    [InlineData("page=0")]
    [InlineData("page=-1")]
    [InlineData("pageSize=0")]
    [InlineData("pageSize=-1")]
    [InlineData("pageSize=999999")]
    public async Task GetClients_InvalidPagination_ReturnsBadRequest(string query)
    {
        await SeedUserAsync("lista.paginacioninvalida@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.paginacioninvalida@example.com", "Password123!");

        var response = await GetClientsAsync($"?{query}", token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Theory]
    [InlineData("status=ValorInvalido")]
    [InlineData("clientType=ValorInvalido")]
    [InlineData("funnel=ValorInvalido")]
    public async Task GetClients_InvalidEnumValues_ReturnsBadRequest(string query)
    {
        await SeedUserAsync("lista.enuminvalido@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.enuminvalido@example.com", "Password123!");

        var response = await GetClientsAsync($"?{query}", token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task GetClients_OrderIsDeterministic()
    {
        await SeedUserAsync("lista.orden@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.orden@example.com", "Password123!");
        await SeedClientAsync("Bruno", "Castro");
        await SeedClientAsync("Ana", "Castro");
        await SeedClientAsync("Luis", "Pineda");

        var response = await GetClientsAsync("", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(3, result!.Items.Count);
        Assert.Equal("Ana", result.Items[0].FirstName);
        Assert.Equal("Bruno", result.Items[1].FirstName);
        Assert.Equal("Luis", result.Items[2].FirstName);
    }

    [Fact]
    public async Task GetClients_ReturnsPagingMetadata()
    {
        await SeedUserAsync("lista.metadatos@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.metadatos@example.com", "Password123!");
        await SeedClientAsync("Meta", "Uno");
        await SeedClientAsync("Meta", "Dos");
        await SeedClientAsync("Meta", "Tres");

        var response = await GetClientsAsync("?page=1&pageSize=2", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(1, result!.Page);
        Assert.Equal(2, result.PageSize);
        Assert.Equal(3, result.TotalItems);
        Assert.Equal(2, result.TotalPages);
    }

    [Fact]
    public async Task GetClients_WithoutPagination_UsesDefaults()
    {
        await SeedUserAsync("lista.defaults@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("lista.defaults@example.com", "Password123!");

        var response = await GetClientsAsync("", token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<ClientListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(1, result!.Page);
        Assert.Equal(20, result.PageSize);
    }

    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true,
        Converters = { new JsonStringEnumConverter() },
    };

    private async Task<HttpResponseMessage> GetClientsAsync(string query, string token)
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        return await client.GetAsync($"/api/clients{query}");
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
        ClientStatus? status = null,
        ClientType? clientType = null,
        ClientFunnel? funnel = null,
        string? phone = null)
    {
        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();

        var client = new Client
        {
            Id = Guid.NewGuid(),
            FirstName = firstName,
            LastName = lastName,
            Phone = phone,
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