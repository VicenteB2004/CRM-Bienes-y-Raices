using System.Net;
using System.Net.Http.Json;
using System.Text;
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

        var property = await SeedPropertyAsync("48210", -2.1894, -79.8891);

        var httpClientSearch = _factory.CreateClient();
        httpClientSearch.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await httpClientSearch.GetAsync($"/api/properties?search={property.Code}&page=1&pageSize=10");

        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Single(result!.Items);
        Assert.Equal(-2.1894, result.Items[0].Latitude);
        Assert.Equal(-79.8891, result.Items[0].Longitude);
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
        Assert.Contains(result!.Items, item => item.Code == "500001");
    }
    [Fact]
    public async Task GetProperty_Authenticated_ReturnsOk()
    {
        await SeedUserAsync("prop.detail@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.detail@example.com", "Password123!");

        var property = await SeedPropertyAsync("510000");

        var httpClientDetail = _factory.CreateClient();
        httpClientDetail.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await httpClientDetail.GetAsync($"/api/properties/{property.Id}");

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
        await SeedUserAsync("prop.persist@example.com", "Password123!");

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var property = new Property
        {
            Id = Guid.NewGuid(),
            Code = "530000",
            Title = "Casa",
            PropertyType = PropertyType.Casa,
            BusinessType = BusinessType.Vender,
            PhysicalStatus = PhysicalStatus.Usado,
            CreatedAt = DateTime.UtcNow,
        };

        context.Properties.Add(property);
        await context.SaveChangesAsync();

        var saved = await context.Properties.SingleAsync(p => p.Id == property.Id);
        Assert.Equal("530000", saved.Code);
        Assert.Equal(DateTimeKind.Utc, saved.CreatedAt.Kind);
    }

    [Fact]
    public async Task PropertyCode_HasValidLength()
    {
        await SeedUserAsync("prop.codelen@example.com", "Password123!");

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
    private async Task<HttpResponseMessage> PostPropertyAsync(CreatePropertyRequest request, string token)
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        return await client.PostAsJsonAsync("/api/properties", request);
    }

    private static CreatePropertyRequest BuildValidCreateRequest()
    {
        return new CreatePropertyRequest
        {
            Title = "Casa en venta",
            PropertyType = PropertyType.Casa,
            BusinessType = BusinessType.Vender,
            PhysicalStatus = PhysicalStatus.Usado,
            Country = "Ecuador",
            Province = "Pichincha",
            City = "Quito",
            Address = "Av. Principal 123",
        };
    }


    [Fact]
    public async Task CreateProperty_Authenticated_ReturnsCreated()
    {
        await SeedUserAsync("prop.create.ok@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.create.ok@example.com", "Password123!");

        var response = await PostPropertyAsync(BuildValidCreateRequest(), token);

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_WithoutToken_ReturnsUnauthorized()
    {
        var response = await _factory.CreateClient()
            .PostAsJsonAsync("/api/properties", BuildValidCreateRequest());

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_EmptyTitle_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.title.empty@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.title.empty@example.com", "Password123!");

        var request = BuildValidCreateRequest();
        request.Title = string.Empty;

        var response = await PostPropertyAsync(request, token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_TitleTooLong_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.title.long@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.title.long@example.com", "Password123!");

        var request = BuildValidCreateRequest();
        request.Title = new string('a', 71);

        var response = await PostPropertyAsync(request, token);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_InvalidPropertyType_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.type.invalid@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.type.invalid@example.com", "Password123!");

        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        var json = "{\"title\":\"Casa\",\"propertyType\":999,\"businessType\":0,\"physicalStatus\":1}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");

        var response = await client.PostAsync("/api/properties", content);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_InvalidBusinessType_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.bus.invalid@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.bus.invalid@example.com", "Password123!");

        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessType\":999,\"physicalStatus\":1}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");

        var response = await client.PostAsync("/api/properties", content);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_InvalidPhysicalStatus_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.phys.invalid@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.phys.invalid@example.com", "Password123!");

        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessType\":0,\"physicalStatus\":999}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");

        var response = await client.PostAsync("/api/properties", content);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_ReturnsGeneratedFields()
    {
        await SeedUserAsync("prop.gen@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.gen@example.com", "Password123!");

        var response = await PostPropertyAsync(BuildValidCreateRequest(), token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);

        Assert.NotNull(result);
        Assert.NotEqual(Guid.Empty, result!.Id);
        Assert.False(string.IsNullOrWhiteSpace(result.Code));
        Assert.True(result.CreatedAt > DateTime.UtcNow.AddMinutes(-1));
        Assert.True(result.CreatedAt <= DateTime.UtcNow.AddMinutes(1));
    }

    [Fact]
    public async Task CreateProperty_GeneratedCodeFormatValid()
    {
        await SeedUserAsync("prop.codefmt@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.codefmt@example.com", "Password123!");

        var response = await PostPropertyAsync(BuildValidCreateRequest(), token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);

        Assert.NotNull(result);
        Assert.True(result!.Code.Length == 5 || result.Code.Length == 6);
        Assert.True(long.TryParse(result.Code, out _));
    }

    [Fact]
    public async Task CreateProperty_PersistsBasicData()
    {
        await SeedUserAsync("prop.persistdata@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.persistdata@example.com", "Password123!");

        var request = BuildValidCreateRequest();
        request.Title = "Departamento Moderno";
        request.PropertyType = PropertyType.Departamento;
        request.BusinessType = BusinessType.Alquiler;
        request.PhysicalStatus = PhysicalStatus.Nuevo;
        request.Country = "Ecuador";
        request.Province = "Guayas";
        request.City = "Guayaquil";
        request.Locality = "Centro";
        request.Zone = "Norte";
        request.PostalCode = "09001";
        request.Address = "Calle 123";

        var response = await PostPropertyAsync(request, token);
        response.EnsureSuccessStatusCode();

        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var saved = await context.Properties.SingleAsync(p => p.Id == result!.Id);

        Assert.Equal("Departamento Moderno", saved.Title);
        Assert.Equal(PropertyType.Departamento, saved.PropertyType);
        Assert.Equal(BusinessType.Alquiler, saved.BusinessType);
        Assert.Equal(PhysicalStatus.Nuevo, saved.PhysicalStatus);
        Assert.Equal("Ecuador", saved.Country);
        Assert.Equal("Guayas", saved.Province);
        Assert.Equal("Guayaquil", saved.City);
        Assert.Equal("Centro", saved.Locality);
        Assert.Equal("Norte", saved.Zone);
        Assert.Equal("09001", saved.PostalCode);
        Assert.Equal("Calle 123", saved.Address);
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

    private async Task<Property> SeedPropertyAsync(
        string code,
        double? latitude = null,
        double? longitude = null)
    {
        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();

        var property = new Property
        {
            Id = Guid.NewGuid(),
            Code = code,
            Title = "Casa",
            PropertyType = PropertyType.Casa,
            BusinessType = BusinessType.Vender,
            PhysicalStatus = PhysicalStatus.Usado,
            Latitude = latitude,
            Longitude = longitude,
            CreatedAt = DateTime.UtcNow,
        };

        context.Properties.Add(property);
        await context.SaveChangesAsync();

        return property;
    }

    [Fact]
    public async Task CreateProperty_WithCoordinates_ReturnsCreatedAndCoordinates()
    {
        await SeedUserAsync("prop.coord.ok@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.coord.ok@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.Latitude = -2.1894;
        request.Longitude = -79.8891;
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.Equal(-2.1894, result!.Latitude);
        Assert.Equal(-79.8891, result.Longitude);
    }

    [Fact]
    public async Task CreateProperty_WithCoordinates_PersistsCoordinates()
    {
        await SeedUserAsync("prop.coord.persist@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.coord.persist@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.Latitude = 0.5;
        request.Longitude = 120.0;
        var response = await PostPropertyAsync(request, token);
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var saved = await context.Properties.SingleAsync(p => p.Id == result!.Id);
        Assert.Equal(0.5, saved.Latitude);
        Assert.Equal(120.0, saved.Longitude);
    }

    [Fact]
    public async Task CreateProperty_LatitudeTooLow_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.lat.low@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.lat.low@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessType\":0,\"physicalStatus\":1,\"latitude\":-91}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_LatitudeTooHigh_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.lat.high@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.lat.high@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessType\":0,\"physicalStatus\":1,\"latitude\":91}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_LongitudeTooLow_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.long.low@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.long.low@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessType\":0,\"physicalStatus\":1,\"longitude\":-181}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_LongitudeTooHigh_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.long.high@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.long.high@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessType\":0,\"physicalStatus\":1,\"longitude\":181}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_WithoutCoordinates_StillWorks()
    {
        await SeedUserAsync("prop.nocoord@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.nocoord@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.Latitude = null;
        request.Longitude = null;
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
    }

    [Fact]
    public async Task GetProperty_ReturnsCoordinates()
    {
        await SeedUserAsync("prop.getcoord@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.getcoord@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.Latitude = 1.0;
        request.Longitude = 2.0;
        var response = await PostPropertyAsync(request, token);
        response.EnsureSuccessStatusCode();
        var created = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        var httpClient = _factory.CreateClient();
        httpClient.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var getResponse = await httpClient.GetAsync($"/api/properties/{created!.Id}");
        getResponse.EnsureSuccessStatusCode();
        var result = await getResponse.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.Equal(1.0, result!.Latitude);
        Assert.Equal(2.0, result.Longitude);
    }

}