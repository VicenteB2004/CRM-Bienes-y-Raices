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
    public async Task GetProperties_SearchByPartialCode_ReturnsProperty()
    {
        await SeedUserAsync("prop.partialcode@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.partialcode@example.com", "Password123!");

        var matching = await SeedPropertyAsync("987654");
        await SeedPropertyAsync("111111");

        var result = await SearchPropertiesAsync("7654", token);

        Assert.Single(result.Items);
        Assert.Equal(matching.Id, result.Items[0].Id);
        Assert.Equal(1, result.TotalItems);
    }

    [Fact]
    public async Task GetProperties_SearchByTitle_ReturnsProperty()
    {
        await SeedUserAsync("prop.search.title@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.search.title@example.com", "Password123!");

        var matching = await SeedPropertyAsync("770001", title: "Casa de Playa");
        await SeedPropertyAsync("770002", title: "Oficina Central");

        var result = await SearchPropertiesAsync("playa", token);

        Assert.Single(result.Items);
        Assert.Equal(matching.Id, result.Items[0].Id);
    }

    [Fact]
    public async Task GetProperties_SearchByAddress_ReturnsProperty()
    {
        await SeedUserAsync("prop.search.address@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.search.address@example.com", "Password123!");

        var matching = await SeedPropertyAsync("770011", address: "Av. Urdesa 123");
        await SeedPropertyAsync("770012", address: "Calle Falsa 456");

        var result = await SearchPropertiesAsync("urdesa", token);

        Assert.Single(result.Items);
        Assert.Equal(matching.Id, result.Items[0].Id);
    }

    [Fact]
    public async Task GetProperties_SearchByCity_ReturnsProperty()
    {
        await SeedUserAsync("prop.search.city@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.search.city@example.com", "Password123!");

        var matching = await SeedPropertyAsync("770021", city: "Guayaquil");
        await SeedPropertyAsync("770022", city: "Quito");

        var result = await SearchPropertiesAsync("guayaquil", token);

        Assert.Single(result.Items);
        Assert.Equal(matching.Id, result.Items[0].Id);
    }

    [Fact]
    public async Task GetProperties_SearchIsCaseInsensitive()
    {
        await SeedUserAsync("prop.search.case@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.search.case@example.com", "Password123!");

        var matching = await SeedPropertyAsync("770031", title: "Departamento Moderno");

        var result = await SearchPropertiesAsync("DEPARTAMENTO", token);

        Assert.Single(result.Items);
        Assert.Equal(matching.Id, result.Items[0].Id);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    public async Task GetProperties_SearchBlank_DoesNotFilter(string? search)
    {
        await SeedUserAsync("prop.search.blank@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.search.blank@example.com", "Password123!");

        await SeedPropertyAsync("770041", title: "Casa Uno");
        await SeedPropertyAsync("770042", title: "Casa Dos");

        var response = await GetPropertiesWithSearchAsync(search, token);
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);

        Assert.NotNull(result);
        Assert.Equal(2, result!.TotalItems);
        Assert.Equal(2, result.Items.Count);
    }

    [Fact]
    public async Task GetProperties_Search_TotalItemsCountsOnlyMatches()
    {
        await SeedUserAsync("prop.search.total@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.search.total@example.com", "Password123!");

        await SeedPropertyAsync("770051", title: "Residencial Norte");
        await SeedPropertyAsync("770052", title: "Residencial Sur");
        await SeedPropertyAsync("770053", title: "Residencial Este");
        await SeedPropertyAsync("770054", title: "Oficina Central");

        var result = await SearchPropertiesAsync("residencial", token);

        Assert.Equal(3, result.TotalItems);
        Assert.Equal(3, result.Items.Count);
    }

    [Fact]
    public async Task GetProperties_Search_PaginationAppliesToFilteredResults()
    {
        await SeedUserAsync("prop.search.paging@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.search.paging@example.com", "Password123!");

        await SeedPropertyAsync("770061", title: "Residencial Uno");
        await SeedPropertyAsync("770062", title: "Residencial Dos");
        await SeedPropertyAsync("770063", title: "Residencial Tres");
        await SeedPropertyAsync("770064", title: "Oficina Central");

        var firstPage = await SearchPropertiesAsync("residencial", token, page: 1, pageSize: 2);
        Assert.Equal(3, firstPage.TotalItems);
        Assert.Equal(2, firstPage.Items.Count);
        Assert.Equal(1, firstPage.Page);
        Assert.Equal(2, firstPage.PageSize);

        var secondPage = await SearchPropertiesAsync("residencial", token, page: 2, pageSize: 2);
        Assert.Equal(3, secondPage.TotalItems);
        Assert.Single(secondPage.Items);
    }

    private async Task<PagedResult<PropertyListItemResponse>> SearchPropertiesAsync(
        string search,
        string token,
        int page = 1,
        int pageSize = 10)
    {
        var response = await GetPropertiesWithSearchAsync(search, token, page, pageSize);
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);
        Assert.NotNull(result);
        return result!;
    }

    private async Task<HttpResponseMessage> GetPropertiesWithSearchAsync(
        string? search,
        string token,
        int page = 1,
        int pageSize = 10)
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var query = $"/api/properties?page={page}&pageSize={pageSize}";
        if (search is not null)
        {
            query += $"&search={Uri.EscapeDataString(search)}";
        }
        return await client.GetAsync(query);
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
            PropertyBusinessTypes = new List<PropertyBusinessType>
            {
                new() { BusinessType = BusinessType.Vender },
            },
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
            BusinessTypes = new List<BusinessType> { BusinessType.Vender },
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

        var json = "{\"title\":\"Casa\",\"propertyType\":999,\"businessTypes\":[0],\"physicalStatus\":1}";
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

        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[999],\"physicalStatus\":1}";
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

        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":999}";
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
        request.BusinessTypes = new List<BusinessType> { BusinessType.Alquiler };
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
        var savedBusinessTypes = await context.PropertyBusinessTypes
            .Where(pbt => pbt.PropertyId == saved.Id)
            .ToListAsync();
        Assert.Contains(savedBusinessTypes, pbt => pbt.BusinessType == BusinessType.Alquiler);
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
        double? longitude = null,
        string? officialIdentifier = null,
        int? yearBuilt = null,
        int? bedrooms = null,
        int? bathrooms = null,
        int? halfBathrooms = null,
        int? garages = null,
        int? floor = null,
        double? privateArea = null,
        double? builtArea = null,
        double? totalArea = null,
        AreaUnit? areaUnit = null,
        List<BusinessType>? businessTypes = null,
        PropertyAvailability availability = PropertyAvailability.Disponible,
        PropertyLabel label = PropertyLabel.Ninguno,
        string title = "Casa",
        string? address = null,
        string? city = null)
    {
        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();

        var property = new Property
        {
            Id = Guid.NewGuid(),
            Code = code,
            Title = title,
            PropertyType = PropertyType.Casa,
            Availability = availability,
            Label = label,
            PropertyBusinessTypes = (businessTypes ?? new List<BusinessType> { BusinessType.Vender })
                .Select(b => new PropertyBusinessType { BusinessType = b })
                .ToList(),
            PhysicalStatus = PhysicalStatus.Usado,
            Latitude = latitude,
            Longitude = longitude,
            Address = address,
            City = city,
            OfficialIdentifier = officialIdentifier,
            YearBuilt = yearBuilt,
            Bedrooms = bedrooms,
            Bathrooms = bathrooms,
            HalfBathrooms = halfBathrooms,
            Garages = garages,
            Floor = floor,
            PrivateArea = privateArea,
            BuiltArea = builtArea,
            TotalArea = totalArea,
            AreaUnit = areaUnit,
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
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"latitude\":-91}";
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
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"latitude\":91}";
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
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"longitude\":-181}";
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
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"longitude\":181}";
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

    [Fact]
    public async Task CreateProperty_WithPhysicalInfo_ReturnsCreatedWithFields()
    {
        await SeedUserAsync("prop.phys.ok@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.phys.ok@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.OfficialIdentifier = "EC-001234";
        request.YearBuilt = 2020;
        request.Bedrooms = 3;
        request.Bathrooms = 2;
        request.HalfBathrooms = 1;
        request.Garages = 2;
        request.Floor = 1;
        request.PrivateArea = 120.50;
        request.BuiltArea = 150.00;
        request.TotalArea = 200.00;
        request.AreaUnit = AreaUnit.M2;
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.Equal("EC-001234", result!.OfficialIdentifier);
        Assert.Equal(2020, result.YearBuilt);
        Assert.Equal(3, result.Bedrooms);
        Assert.Equal(2, result.Bathrooms);
        Assert.Equal(1, result.HalfBathrooms);
        Assert.Equal(2, result.Garages);
        Assert.Equal(1, result.Floor);
        Assert.Equal(120.50, result.PrivateArea);
        Assert.Equal(150.00, result.BuiltArea);
        Assert.Equal(200.00, result.TotalArea);
        Assert.Equal(AreaUnit.M2, result.AreaUnit);
    }

    [Fact]
    public async Task CreateProperty_WithoutPhysicalInfo_ReturnsCreated()
    {
        await SeedUserAsync("prop.phys.none@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.phys.none@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_WithPhysicalInfo_PersistsFields()
    {
        await SeedUserAsync("prop.phys.persist@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.phys.persist@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.OfficialIdentifier = "OF-1";
        request.YearBuilt = 1995;
        request.Bedrooms = 2;
        request.Bathrooms = 1;
        request.HalfBathrooms = 0;
        request.Garages = 1;
        request.Floor = 2;
        request.PrivateArea = 80.0;
        request.BuiltArea = 90.0;
        request.TotalArea = 100.0;
        request.AreaUnit = AreaUnit.Hectareas;
        var response = await PostPropertyAsync(request, token);
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var saved = await context.Properties.SingleAsync(p => p.Id == result!.Id);
        Assert.Equal("OF-1", saved.OfficialIdentifier);
        Assert.Equal(1995, saved.YearBuilt);
        Assert.Equal(2, saved.Bedrooms);
        Assert.Equal(1, saved.Bathrooms);
        Assert.Equal(0, saved.HalfBathrooms);
        Assert.Equal(1, saved.Garages);
        Assert.Equal(2, saved.Floor);
        Assert.Equal(80.0, saved.PrivateArea);
        Assert.Equal(90.0, saved.BuiltArea);
        Assert.Equal(100.0, saved.TotalArea);
        Assert.Equal(AreaUnit.Hectareas, saved.AreaUnit);
    }

    [Fact]
    public async Task CreateProperty_BedroomsNegative_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.bed.neg@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.bed.neg@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"bedrooms\":-1}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_BathroomsNegative_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.bath.neg@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.bath.neg@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"bathrooms\":-2}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_HalfBathroomsNegative_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.half.neg@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.half.neg@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"halfBathrooms\":-1}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_GaragesNegative_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.gar.neg@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.gar.neg@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"garages\":-1}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_FloorNegative_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.floor.neg@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.floor.neg@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"floor\":-1}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_PrivateAreaNegative_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.parea.neg@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.parea.neg@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"privateArea\":-10.5}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_BuiltAreaNegative_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.barea.neg@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.barea.neg@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"builtArea\":-1}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_TotalAreaNegative_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.tarea.neg@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.tarea.neg@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"totalArea\":-1}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_AreaUnitInvalid_ReturnsBadRequest()
    {
        await SeedUserAsync("prop.unit.inv@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.unit.inv@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"areaUnit\":5}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task CreateProperty_YearBuilt_SavesAndReturns()
    {
        await SeedUserAsync("prop.year.ok@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.year.ok@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.YearBuilt = 1980;
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.Equal(1980, result!.YearBuilt);
    }

    [Fact]
    public async Task GetProperty_ReturnsPhysicalInfo()
    {
        await SeedUserAsync("prop.get.phys@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.get.phys@example.com", "Password123!");
        var property = await SeedPropertyAsync("98210", null, null, "OFF-123", 2010, 4, 3, 1, 2, 0, 200.0, 220.0, 300.0, AreaUnit.Cuadras);
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await client.GetAsync($"/api/properties/{property.Id}");
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.Equal("OFF-123", result!.OfficialIdentifier);
        Assert.Equal(2010, result.YearBuilt);
        Assert.Equal(4, result.Bedrooms);
        Assert.Equal(3, result.Bathrooms);
        Assert.Equal(1, result.HalfBathrooms);
        Assert.Equal(2, result.Garages);
        Assert.Equal(0, result.Floor);
        Assert.Equal(200.0, result.PrivateArea);
        Assert.Equal(220.0, result.BuiltArea);
        Assert.Equal(300.0, result.TotalArea);
        Assert.Equal(AreaUnit.Cuadras, result.AreaUnit);
    }

    [Fact]
    public async Task GetProperties_List_ReturnsPhysicalInfo()
    {
        await SeedUserAsync("prop.list.phys@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.list.phys@example.com", "Password123!");
        var property = await SeedPropertyAsync("98211", null, null, "OFF-456", 2015, 2, 1, 0, 1, 5, 50.0, 60.0, 70.0, AreaUnit.Varas);
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await client.GetAsync($"/api/properties?search={property.Code}&page=1&pageSize=10");
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);
        Assert.NotNull(result);
        Assert.Single(result!.Items);
        Assert.Equal("OFF-456", result.Items[0].OfficialIdentifier);
        Assert.Equal(2015, result.Items[0].YearBuilt);
        Assert.Equal(2, result.Items[0].Bedrooms);
        Assert.Equal(1, result.Items[0].Bathrooms);
        Assert.Equal(0, result.Items[0].HalfBathrooms);
        Assert.Equal(1, result.Items[0].Garages);
        Assert.Equal(5, result.Items[0].Floor);
        Assert.Equal(50.0, result.Items[0].PrivateArea);
        Assert.Equal(60.0, result.Items[0].BuiltArea);
        Assert.Equal(70.0, result.Items[0].TotalArea);
        Assert.Equal(AreaUnit.Varas, result.Items[0].AreaUnit);
    }

    [Fact]
    public async Task GetProperties_ExistingPropertyWithoutPhysicalInfo_StillListed()
    {
        await SeedUserAsync("prop.list.compat@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.list.compat@example.com", "Password123!");
        var property = await SeedPropertyAsync("98212");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await client.GetAsync($"/api/properties?search={property.Code}&page=1&pageSize=10");
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);
        Assert.NotNull(result);
        Assert.Single(result!.Items);
        Assert.Equal(property.Id, result.Items[0].Id);
        Assert.Equal(property.Code, result.Items[0].Code);
        Assert.Null(result.Items[0].OfficialIdentifier);
        Assert.Null(result.Items[0].YearBuilt);
        Assert.Null(result.Items[0].Bedrooms);
    }

    [Fact]
    public async Task CreateProperty_WithoutFeatures_CreatesWithEmptyFeatures()
    {
        await SeedUserAsync("prop.feat.none@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.feat.none@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.NotNull(result!.Features);
        Assert.Empty(result.Features);
    }

    [Fact]
    public async Task CreateProperty_WithFeatures_ReturnsAndPersistsFeatures()
    {
        await SeedUserAsync("prop.feat.many@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.feat.many@example.com", "Password123!");
        var featureIds = await GetFeatureIdsAsync(3);
        var request = BuildValidCreateRequest();
        request.FeatureIds = featureIds;
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.Equal(3, result!.Features.Count);
        Assert.All(result.Features, f => Assert.Contains(f.Id, featureIds));

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var saved = await context.PropertyFeatures
            .Where(pf => pf.PropertyId == result.Id)
            .ToListAsync();
        Assert.Equal(3, saved.Count);
        Assert.All(featureIds, id => Assert.Contains(saved, pf => pf.FeatureId == id));
    }

    [Fact]
    public async Task GetProperty_WithFeatures_ReturnsFeatures()
    {
        await SeedUserAsync("prop.feat.detail@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.feat.detail@example.com", "Password123!");
        var featureIds = await GetFeatureIdsAsync(2);
        var request = BuildValidCreateRequest();
        request.FeatureIds = featureIds;
        var response = await PostPropertyAsync(request, token);
        response.EnsureSuccessStatusCode();
        var created = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);

        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var detailResponse = await client.GetAsync($"/api/properties/{created!.Id}");
        detailResponse.EnsureSuccessStatusCode();
        var result = await detailResponse.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.Equal(2, result!.Features.Count);
        Assert.All(result.Features, f => Assert.False(string.IsNullOrWhiteSpace(f.Name)));
    }

    [Fact]
    public async Task GetProperties_WithFeatures_ReturnsFeaturesInList()
    {
        await SeedUserAsync("prop.feat.list@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.feat.list@example.com", "Password123!");
        var featureIds = await GetFeatureIdsAsync(2);
        var request = BuildValidCreateRequest();
        request.FeatureIds = featureIds;
        var createResponse = await PostPropertyAsync(request, token);
        createResponse.EnsureSuccessStatusCode();
        var created = await createResponse.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);

        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var listResponse = await client.GetAsync($"/api/properties?search={created!.Code}&page=1&pageSize=10");
        listResponse.EnsureSuccessStatusCode();
        var result = await listResponse.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);
        Assert.NotNull(result);
        Assert.Single(result!.Items);
        Assert.Equal(2, result.Items[0].Features.Count);
    }

    [Fact]
    public async Task GetProperties_ExistingPropertyWithoutFeatures_ReturnsEmptyCollection()
    {
        await SeedUserAsync("prop.feat.compat@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.feat.compat@example.com", "Password123!");
        var property = await SeedPropertyAsync("97210");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await client.GetAsync($"/api/properties/{property.Id}");
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.NotNull(result!.Features);
        Assert.Empty(result.Features);
    }

    [Fact]
    public async Task CreateProperty_WithNonexistentFeature_ReturnsBadRequestAndNoPersist()
    {
        await SeedUserAsync("prop.feat.missing@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.feat.missing@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.FeatureIds = new List<Guid> { Guid.NewGuid() };
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Properties.AnyAsync(p => p.Title == request.Title));
    }

    [Fact]
    public async Task CreateProperty_WithDuplicateFeature_ReturnsBadRequestAndNoPersist()
    {
        await SeedUserAsync("prop.feat.dup@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.feat.dup@example.com", "Password123!");
        var featureId = (await GetFeatureIdsAsync(1))[0];
        var request = BuildValidCreateRequest();
        request.FeatureIds = new List<Guid> { featureId, featureId };
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Properties.AnyAsync(p => p.Title == request.Title));
    }

    private async Task<List<Guid>> GetFeatureIdsAsync(int count)
    {
        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        return await context.Features
            .OrderBy(f => f.Name)
            .Select(f => f.Id)
            .Take(count)
            .ToListAsync();
    }

    [Fact]
    public async Task FeatureCatalog_IsInitializedWith15Features()
    {
        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var features = await context.Features.ToListAsync();
        Assert.Equal(15, features.Count);
        Assert.Equal(7, features.Count(f => f.Category == FeatureCategory.Interna));
        Assert.Equal(8, features.Count(f => f.Category == FeatureCategory.Externa));
    }

    [Fact]
    public async Task CreateProperty_WithSingleBusinessType_ReturnsAndPersists()
    {
        await SeedUserAsync("prop.bus.single@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.bus.single@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.BusinessTypes = new List<BusinessType> { BusinessType.Alquiler };
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.Equal(new[] { BusinessType.Alquiler }, result!.BusinessTypes);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var saved = await context.PropertyBusinessTypes
            .Where(pbt => pbt.PropertyId == result.Id)
            .ToListAsync();
        Assert.Single(saved);
        Assert.Equal(BusinessType.Alquiler, saved[0].BusinessType);
    }

    [Fact]
    public async Task CreateProperty_WithMultipleBusinessTypes_ReturnsAndPersists()
    {
        await SeedUserAsync("prop.bus.multi@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.bus.multi@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.BusinessTypes = new List<BusinessType>
        {
            BusinessType.Vender,
            BusinessType.Alquiler,
            BusinessType.Permutar,
        };
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.Equal(3, result!.BusinessTypes.Count);
        Assert.Contains(BusinessType.Vender, result.BusinessTypes);
        Assert.Contains(BusinessType.Alquiler, result.BusinessTypes);
        Assert.Contains(BusinessType.Permutar, result.BusinessTypes);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var saved = await context.PropertyBusinessTypes
            .Where(pbt => pbt.PropertyId == result.Id)
            .ToListAsync();
        Assert.Equal(3, saved.Count);
    }

    [Fact]
    public async Task GetProperty_ReturnsBusinessTypes()
    {
        await SeedUserAsync("prop.bus.detail@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.bus.detail@example.com", "Password123!");
        var property = await SeedPropertyAsync(
            "96310",
            businessTypes: new List<BusinessType> { BusinessType.Vender, BusinessType.Permutar });
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await client.GetAsync($"/api/properties/{property.Id}");
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.Equal(2, result!.BusinessTypes.Count);
        Assert.Contains(BusinessType.Vender, result.BusinessTypes);
        Assert.Contains(BusinessType.Permutar, result.BusinessTypes);
    }

    [Fact]
    public async Task GetProperties_List_ReturnsBusinessTypes()
    {
        await SeedUserAsync("prop.bus.list@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.bus.list@example.com", "Password123!");
        var property = await SeedPropertyAsync(
            "96311",
            businessTypes: new List<BusinessType> { BusinessType.Alquiler });
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await client.GetAsync($"/api/properties?search={property.Code}&page=1&pageSize=10");
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);
        Assert.NotNull(result);
        Assert.Single(result!.Items);
        Assert.Equal(new[] { BusinessType.Alquiler }, result.Items[0].BusinessTypes);
    }

    [Fact]
    public async Task CreateProperty_WithoutBusinessTypes_ReturnsBadRequestAndNoPersist()
    {
        await SeedUserAsync("prop.bus.none@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.bus.none@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.BusinessTypes = null;
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Properties.AnyAsync(p => p.Title == request.Title));
    }

    [Fact]
    public async Task CreateProperty_WithEmptyBusinessTypes_ReturnsBadRequestAndNoPersist()
    {
        await SeedUserAsync("prop.bus.empty@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.bus.empty@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.BusinessTypes = new List<BusinessType>();
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Properties.AnyAsync(p => p.Title == request.Title));
    }

    [Fact]
    public async Task CreateProperty_WithDuplicateBusinessTypes_ReturnsBadRequestAndNoPersist()
    {
        await SeedUserAsync("prop.bus.dup@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.bus.dup@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.BusinessTypes = new List<BusinessType> { BusinessType.Vender, BusinessType.Vender };
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Properties.AnyAsync(p => p.Title == request.Title));
    }

    [Fact]
    public async Task CreateProperty_WithInvalidBusinessTypeValue_ReturnsBadRequestAndNoPersist()
    {
        await SeedUserAsync("prop.bus.badvalue@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.bus.badvalue@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.BusinessTypes = new List<BusinessType> { (BusinessType)999 };
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Properties.AnyAsync(p => p.Title == request.Title));
    }

    [Fact]
    public async Task CreateProperty_WithAvailabilityAndLabel_ReturnsAndPersists()
    {
        await SeedUserAsync("prop.avail.ok@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.avail.ok@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa Etiquetada\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"availability\":\"Alquilado\",\"label\":\"Reservado\"}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);

        var body = await response.Content.ReadAsStringAsync();
        Assert.Contains("\"availability\":\"Alquilado\"", body);
        Assert.Contains("\"label\":\"Reservado\"", body);

        var result = JsonSerializer.Deserialize<PropertyResponse>(body, JsonOptions);
        Assert.NotNull(result);
        Assert.Equal(PropertyAvailability.Alquilado, result!.Availability);
        Assert.Equal(PropertyLabel.Reservado, result.Label);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var saved = await context.Properties.SingleAsync(p => p.Id == result.Id);
        Assert.Equal(PropertyAvailability.Alquilado, saved.Availability);
        Assert.Equal(PropertyLabel.Reservado, saved.Label);
    }

    [Fact]
    public async Task CreateProperty_WithoutAvailabilityAndLabel_UsesDefaults()
    {
        await SeedUserAsync("prop.avail.default@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.avail.default@example.com", "Password123!");
        var request = BuildValidCreateRequest();
        request.Availability = null;
        request.Label = null;
        var response = await PostPropertyAsync(request, token);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.Equal(PropertyAvailability.Disponible, result!.Availability);
        Assert.Equal(PropertyLabel.Ninguno, result.Label);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var saved = await context.Properties.SingleAsync(p => p.Id == result.Id);
        Assert.Equal(PropertyAvailability.Disponible, saved.Availability);
        Assert.Equal(PropertyLabel.Ninguno, saved.Label);
    }

    [Fact]
    public async Task CreateProperty_InvalidAvailabilityNumeric_ReturnsBadRequestAndNoPersist()
    {
        await SeedUserAsync("prop.avail.badnum@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.avail.badnum@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa Bad Num\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"availability\":999}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Properties.AnyAsync(p => p.Title == "Casa Bad Num"));
    }

    [Fact]
    public async Task CreateProperty_UnknownAvailabilityText_ReturnsBadRequestAndNoPersist()
    {
        await SeedUserAsync("prop.avail.badtext@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.avail.badtext@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa Bad Text\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"availability\":\"Ocupado\"}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Properties.AnyAsync(p => p.Title == "Casa Bad Text"));
    }

    [Fact]
    public async Task CreateProperty_InvalidLabelNumeric_ReturnsBadRequestAndNoPersist()
    {
        await SeedUserAsync("prop.label.badnum@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.label.badnum@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa Label Bad Num\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"label\":999}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Properties.AnyAsync(p => p.Title == "Casa Label Bad Num"));
    }

    [Fact]
    public async Task CreateProperty_UnknownLabelText_ReturnsBadRequestAndNoPersist()
    {
        await SeedUserAsync("prop.label.badtext@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.label.badtext@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa Label Bad Text\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"label\":\"Invalida\"}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Properties.AnyAsync(p => p.Title == "Casa Label Bad Text"));
    }

    [Fact]
    public async Task CreateProperty_AvailabilityNumericZero_ReturnsBadRequestAndNoPersist()
    {
        await SeedUserAsync("prop.avail.zero@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.avail.zero@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa Avail Zero\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"availability\":0}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Properties.AnyAsync(p => p.Title == "Casa Avail Zero"));
    }

    [Fact]
    public async Task CreateProperty_LabelNumericZero_ReturnsBadRequestAndNoPersist()
    {
        await SeedUserAsync("prop.label.zero@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.label.zero@example.com", "Password123!");
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var json = "{\"title\":\"Casa Label Zero\",\"propertyType\":0,\"businessTypes\":[0],\"physicalStatus\":1,\"label\":0}";
        var content = new StringContent(json, System.Text.Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/api/properties", content);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Properties.AnyAsync(p => p.Title == "Casa Label Zero"));
    }

    [Fact]
    public async Task GetProperty_ReturnsAvailabilityAndLabel()
    {
        await SeedUserAsync("prop.avail.detail@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.avail.detail@example.com", "Password123!");
        var property = await SeedPropertyAsync(
            "96410",
            availability: PropertyAvailability.Vendido,
            label: PropertyLabel.Vendido);
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await client.GetAsync($"/api/properties/{property.Id}");
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PropertyResponse>(JsonOptions);
        Assert.NotNull(result);
        Assert.Equal(PropertyAvailability.Vendido, result!.Availability);
        Assert.Equal(PropertyLabel.Vendido, result.Label);
    }

    [Fact]
    public async Task GetProperties_List_ReturnsAvailabilityAndLabel()
    {
        await SeedUserAsync("prop.avail.list@example.com", "Password123!");
        var token = await LoginAndGetTokenAsync("prop.avail.list@example.com", "Password123!");
        var property = await SeedPropertyAsync(
            "96411",
            availability: PropertyAvailability.Alquilado,
            label: PropertyLabel.Alquilado);
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        var response = await client.GetAsync($"/api/properties?search={property.Code}&page=1&pageSize=10");
        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<PagedResult<PropertyListItemResponse>>(JsonOptions);
        Assert.NotNull(result);
        Assert.Single(result!.Items);
        Assert.Equal(PropertyAvailability.Alquilado, result.Items[0].Availability);
        Assert.Equal(PropertyLabel.Alquilado, result.Items[0].Label);
    }
}
