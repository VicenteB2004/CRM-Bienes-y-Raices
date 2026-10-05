using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Travi.Application.DTOs;
using Travi.Application.DTOs.Auth;
using Travi.Application.DTOs.Properties;
using Travi.Domain.Entities;
using Travi.Domain.Enums;
using Travi.Infrastructure.Data;
using Travi.Infrastructure.Security;

namespace Travi.API.Tests;

public class PropertyTests : IDisposable
{
    private readonly TraviApiFactory _factory;

    public PropertyTests()
    {
        _factory = new TraviApiFactory();
    }

    public void Dispose()
    {
        _factory.Dispose();
    }

    [Fact]
    public async Task GetProperties_WithoutToken_ReturnsUnauthorized()
    {
        var response = await _factory.CreateClient()
            .GetAsync("/api/properties?page=1&pageSize=10");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task GetProperties_Authenticated_ReturnsOk()
    {
        await SeedUserAsync("prop.auth@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.auth@example.com", "Password123!");

        var response = await GetPropertiesAsync(token);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task GetProperties_ReturnsPagedResult()
    {
        await SeedUserAsync("prop.paged@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.paged@example.com", "Password123!");

        var response = await GetPropertiesAsync(token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.NotNull(result!.Items);
        Assert.Equal(1, result.Page);
        Assert.Equal(10, result.PageSize);
        Assert.True(result.TotalItems >= 0);
        Assert.True(result.TotalPages >= 0);
    }

    [Fact]
    public async Task GetProperties_PaginationWorks()
    {
        await SeedUserAsync("prop.paginate@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.paginate@example.com", "Password123!");

        await SeedPropertyAsync("100001");
        await SeedPropertyAsync("100002");

        var httpClientPag = _factory.CreateClient();
        httpClientPag.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await httpClientPag.GetAsync("/api/properties?page=1&pageSize=1");

        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(1, result!.Items.Count);
        Assert.Equal(1, result.Page);
        Assert.Equal(1, result.PageSize);
        Assert.True(result.TotalItems >= 2);
    }

    [Fact]
    public async Task GetProperties_SearchByExactCode_ReturnsProperty()
    {
        await SeedUserAsync("prop.search@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.search@example.com", "Password123!");

        var property = await SeedPropertyAsync("48210");

        var httpClientSearch = _factory.CreateClient();
        httpClientSearch.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await httpClientSearch.GetAsync($"/api/properties?search={property.Code}&page=1&pageSize=10");

        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Single(result!.Items);
        Assert.Equal(property.Code, result.Items[0].Code);
        Assert.Equal(property.Id, result.Items[0].Id);
    }

    [Fact]
    public async Task GetProperties_SearchWithNoResults_ReturnsEmptyCollection()
    {
        await SeedUserAsync("prop.empty@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.empty@example.com", "Password123!");

        var httpClientEmpty = _factory.CreateClient();
        httpClientEmpty.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await httpClientEmpty.GetAsync("/api/properties?search=999999999&page=1&pageSize=10");

        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Empty(result!.Items);
        Assert.Equal(0, result.TotalItems);
    }

    [Fact]
    public async Task GetProperties_NonNumericSearch_DoesNotFilterByCode()
    {
        await SeedUserAsync("prop.nonnumeric@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.nonnumeric@example.com", "Password123!");

        await SeedPropertyAsync("500001");

        var httpClientNonNum = _factory.CreateClient();
        httpClientNonNum.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await httpClientNonNum.GetAsync("/api/properties?search=abc&page=1&pageSize=10");

        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Single(result!.Items);
        Assert.Equal("500001", result.Items[0].Code);
        Assert.Equal(1, result.TotalItems);
    }

    [Fact]
    public async Task GetProperty_Authenticated_ReturnsOk()
    {
        await SeedUserAsync("prop.detail@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.detail@example.com", "Password123!");

        var property = await SeedPropertyAsync("510000");

        var httpClient = _factory.CreateClient();
        httpClient.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await httpClient.GetAsync($"/api/properties/{property.Id}");

        response.EnsureSuccessStatusCode();
    }

    [Fact]
    public async Task GetProperty_Existing_ReturnsCorrectData()
    {
        await SeedUserAsync("prop.detaildata@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.detaildata@example.com", "Password123!");

        var property = await SeedPropertyAsync("520123");

        var httpClientDetail = _factory.CreateClient();
        httpClientDetail.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await httpClientDetail.GetAsync($"/api/properties/{property.Id}");

        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(property.Id, result!.Id);
        Assert.Equal(property.Code, result.Code);
        Assert.True(result.CreatedAt > DateTime.UtcNow.AddMinutes(-1));
        Assert.True(result.CreatedAt <= DateTime.UtcNow.AddMinutes(1));
    }

    [Fact]
    public async Task GetProperty_NonExisting_ReturnsNotFound()
    {
        await SeedUserAsync("prop.notfound@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.notfound@example.com", "Password123!");

        var httpClientNotFound = _factory.CreateClient();
        httpClientNotFound.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await httpClientNotFound.GetAsync($"/api/properties/{Guid.NewGuid()}");

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task Property_PersistsCorrectlyInDbContext()
    {
        

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var property = new Property
        {
            Id = Guid.NewGuid(),
            Code = "530000",
            CreatedAt = DateTime.UtcNow,
        };

        context.Properties.Add(property);
        await context.SaveChangesAsync();

        var saved = await context.Properties.SingleAsync(p => p.Id == property.Id);
        Assert.Equal("530000", saved.Code);
        Assert.Equal(DateTimeKind.Utc, saved.CreatedAt.Kind);
    }

    [Fact]
    public void  PropertyCode_HasValidLength()
    {
        

        using var scope = _factory.Services.CreateScope();
        var propertyService = scope.ServiceProvider.GetRequiredService<Travi.Application.Interfaces.IPropertyService>() as Travi.Infrastructure.Services.PropertyService;
        Assert.NotNull(propertyService);
        for (int i = 0; i < 10; i++)
        {
            var generatedCode = propertyService!.GenerateCode();
            Assert.True(generatedCode.Length == 5 || generatedCode.Length == 6, $"Code length {generatedCode.Length} for {generatedCode}");
            Assert.True(long.TryParse(generatedCode, out _), $"Code not numeric: {generatedCode}");
        }
    }

    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true,
        Converters = { new JsonStringEnumConverter() },
    };

    private async Task<HttpResponseMessage> GetPropertiesAsync(string token)
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        return await client.GetAsync("/api/properties?page=1&pageSize=10");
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

    private async Task<Property> SeedPropertyAsync(string code)
    {
        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();

        var property = new Property
        {
            Id = Guid.NewGuid(),
            Code = code,
            CreatedAt = DateTime.UtcNow,
        };

        context.Properties.Add(property);
        await context.SaveChangesAsync();

        return property;
    }
}