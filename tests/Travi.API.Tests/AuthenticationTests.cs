using System.IdentityModel.Tokens.Jwt;
using System.Net;
using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Travi.Application.DTOs.Auth;
using Travi.Application.DTOs.Users;
using Travi.Domain.Entities;
using Travi.Domain.Enums;
using Travi.Infrastructure.Data;
using Travi.Infrastructure.Security;

namespace Travi.API.Tests;

public class AuthenticationTests : IDisposable
{
    private readonly TraviApiFactory _factory;

    public AuthenticationTests()
    {
        _factory = new TraviApiFactory();
    }

    public void Dispose()
    {
        _factory.Dispose();
    }

    [Fact]
    public async Task Login_WithValidCredentials_ReturnsToken()
    {
        var user = await SeedUserAsync("usuario.activo@example.com", "Password123!");

        var response = await _factory.CreateClient().PostAsJsonAsync(
            "/api/auth/login",
            new LoginRequest
            {
                Email = "usuario.activo@example.com",
                Password = "Password123!",
            });

        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<LoginResponse>();

        Assert.NotNull(result);
        Assert.False(string.IsNullOrWhiteSpace(result!.Token));
        Assert.True(result.ExpiresAt > DateTime.UtcNow);

        var handler = new JwtSecurityTokenHandler();
        var token = handler.ReadJwtToken(result.Token);
        Assert.Contains(token.Claims, c => c.Type == JwtRegisteredClaimNames.Sub && c.Value == user.Id.ToString());
    }

    [Fact]
    public async Task Login_WithWrongPassword_ReturnsUnauthorized()
    {
        await SeedUserAsync("password.incorrecta@example.com", "Password123!");

        var response = await _factory.CreateClient().PostAsJsonAsync(
            "/api/auth/login",
            new LoginRequest
            {
                Email = "password.incorrecta@example.com",
                Password = "PasswordIncorrecta!",
            });

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Login_WithUnknownEmail_ReturnsUnauthorized()
    {
        var response = await _factory.CreateClient().PostAsJsonAsync(
            "/api/auth/login",
            new LoginRequest
            {
                Email = "no.existe@example.com",
                Password = "Password123!",
            });

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Login_WithInactiveUser_ReturnsUnauthorized()
    {
        await SeedUserAsync("usuario.inactivo@example.com", "Password123!", isActive: false);

        var response = await _factory.CreateClient().PostAsJsonAsync(
            "/api/auth/login",
            new LoginRequest
            {
                Email = "usuario.inactivo@example.com",
                Password = "Password123!",
            });

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task LoginCaseSensitivity_EmailMatchesIgnoringCase()
    {
        await SeedUserAsync("case.test@example.com", "Password123!");

        var response = await _factory.CreateClient().PostAsJsonAsync(
            "/api/auth/login",
            new LoginRequest
            {
                Email = "CASE.TEST@example.com",
                Password = "Password123!",
            });

        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<LoginResponse>();
        Assert.NotNull(result);
        Assert.False(string.IsNullOrWhiteSpace(result!.Token));
    }

    [Fact]
    public async Task GetUsers_WithoutToken_ReturnsUnauthorized()
    {
        var response = await _factory.CreateClient().GetAsync("/api/users");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task GetUsers_WithValidToken_ReturnsOk()
    {
        await SeedUserAsync("token.valido@example.com", "Password123!");

        var loginResponse = await _factory.CreateClient().PostAsJsonAsync(
            "/api/auth/login",
            new LoginRequest
            {
                Email = "token.valido@example.com",
                Password = "Password123!",
            });
        loginResponse.EnsureSuccessStatusCode();
        var loginResult = await loginResponse.Content.ReadFromJsonAsync<LoginResponse>();

        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", loginResult!.Token);

        var response = await client.GetAsync("/api/users");

        response.EnsureSuccessStatusCode();
    }

    [Fact]
    public async Task GetUsers_WithInvalidToken_ReturnsUnauthorized()
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", "token-invalido");

        var response = await client.GetAsync("/api/users");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task CreateUser_WithoutToken_ReturnsUnauthorized()
    {
        var response = await _factory.CreateClient().PostAsJsonAsync(
            "/api/users",
            CreateUserRequest());

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);

        var body = await response.Content.ReadAsStringAsync();
        Assert.DoesNotContain("password", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("secret", body, StringComparison.OrdinalIgnoreCase);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Users.AnyAsync(u => u.Email == "anonimo.crear@example.com"));
    }

    [Fact]
    public async Task CreateUser_WithInvalidToken_ReturnsUnauthorized()
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", "token-invalido");

        var response = await client.PostAsJsonAsync("/api/users", CreateUserRequest());

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Users.AnyAsync(u => u.Email == "anonimo.crear@example.com"));
    }

    [Fact]
    public async Task CreateUser_WithValidToken_CreatesUser()
    {
        await SeedUserAsync("creador.usuarios@example.com", "Password123!", role: UserRole.Ceo);
        var token = await LoginAndGetTokenAsync("creador.usuarios@example.com", "Password123!");

        var request = new CreateUserRequest
        {
            FirstName = "Nuevo",
            LastName = "Usuario",
            Email = "creado.con.token@example.com",
            Password = "Password123!",
            Role = UserRole.Advisor,
        };

        var response = await PostUserAsync(request, token);

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.True(await context.Users.AnyAsync(u => u.Email == request.Email));
    }

    [Fact]
    public async Task CreateUser_WithRole_PersistsRole()
    {
        await SeedUserAsync("creador.roles@example.com", "Password123!", role: UserRole.Ceo);
        var token = await LoginAndGetTokenAsync("creador.roles@example.com", "Password123!");

        var request = new CreateUserRequest
        {
            FirstName = "Rol",
            LastName = "Persistido",
            Email = "rol.persistido@example.com",
            Password = "Password123!",
            Role = UserRole.Subadmin,
        };

        var response = await PostUserAsync(request, token);

        response.EnsureSuccessStatusCode();

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var user = await context.Users.SingleAsync(u => u.Email == request.Email);

        Assert.Equal(UserRole.Subadmin, user.Role);
    }

    [Theory]
    [InlineData(UserRole.Admin)]
    [InlineData(UserRole.Subadmin)]
    [InlineData(UserRole.FranchiseLeader)]
    [InlineData(UserRole.Advisor)]
    public async Task CreateUser_WithNonCeoRole_ReturnsForbidden(UserRole callerRole)
    {
        await SeedUserAsync("creador.no.ceo@example.com", "Password123!", role: callerRole);
        var token = await LoginAndGetTokenAsync("creador.no.ceo@example.com", "Password123!");

        var request = new CreateUserRequest
        {
            FirstName = "Intento",
            LastName = "NoAutorizado",
            Email = "intento.no.autorizado@example.com",
            Password = "Password123!",
            Role = UserRole.Advisor,
        };

        var response = await PostUserAsync(request, token);

        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);
    }

    [Fact]
    public async Task CreateUser_WithNonCeoRole_DoesNotCreateUser()
    {
        await SeedUserAsync("creador.no.ceo@example.com", "Password123!", role: UserRole.Admin);
        var token = await LoginAndGetTokenAsync("creador.no.ceo@example.com", "Password123!");

        var request = new CreateUserRequest
        {
            FirstName = "Intento",
            LastName = "NoAutorizado",
            Email = "intento.no.autorizado@example.com",
            Password = "Password123!",
            Role = UserRole.Advisor,
        };

        var response = await PostUserAsync(request, token);

        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Users.AnyAsync(u => u.Email == request.Email));
    }

    [Fact]
    public async Task CreateUser_WithNonCeoRole_SendingCeoRole_DoesNotAssignCeoRole()
    {
        await SeedUserAsync("creador.no.ceo@example.com", "Password123!", role: UserRole.Admin);
        var token = await LoginAndGetTokenAsync("creador.no.ceo@example.com", "Password123!");

        var request = new CreateUserRequest
        {
            FirstName = "Autoasignacion",
            LastName = "Ceo",
            Email = "autoasignacion.ceo@example.com",
            Password = "Password123!",
            Role = UserRole.Ceo,
        };

        var response = await PostUserAsync(request, token);

        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Users.AnyAsync(u => u.Email == request.Email));
        Assert.False(await context.Users.AnyAsync(u => u.Role == UserRole.Ceo));
    }

    [Fact]
    public async Task CreateUser_WithoutCeoConfigured_ReturnsForbidden()
    {
        await SeedUserAsync("admin.sin.ceo@example.com", "Password123!", role: UserRole.Admin);
        var token = await LoginAndGetTokenAsync("admin.sin.ceo@example.com", "Password123!");

        var request = new CreateUserRequest
        {
            FirstName = "Antes",
            LastName = "DeConfigurar",
            Email = "antes.de.configurar@example.com",
            Password = "Password123!",
            Role = UserRole.Advisor,
        };

        var response = await PostUserAsync(request, token);

        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Users.AnyAsync(u => u.Email == request.Email));
    }

    [Fact]
    public async Task CreateUser_WithInactiveCeo_ReturnsForbidden()
    {
        await SeedUserAsync("ceo.inactivo@example.com", "Password123!", role: UserRole.Ceo);
        var token = await LoginAndGetTokenAsync("ceo.inactivo@example.com", "Password123!");

        using (var scope = _factory.Services.CreateScope())
        {
            var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
            var ceo = await context.Users.SingleAsync(u => u.Email == "ceo.inactivo@example.com");
            ceo.IsActive = false;
            await context.SaveChangesAsync();
        }

        var request = new CreateUserRequest
        {
            FirstName = "Con",
            LastName = "CeoInactivo",
            Email = "con.ceo.inactivo@example.com",
            Password = "Password123!",
            Role = UserRole.Advisor,
        };

        var response = await PostUserAsync(request, token);

        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);

        using var scopeAfter = _factory.Services.CreateScope();
        var contextAfter = scopeAfter.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await contextAfter.Users.AnyAsync(u => u.Email == request.Email));
    }

    [Fact]
    public async Task CreateUser_WithInactiveCeo_AndAnotherActiveCeo_ReturnsForbidden()
    {
        await SeedUserAsync("ceo.activo.testigo@example.com", "Password123!", role: UserRole.Ceo);
        await SeedUserAsync("ceo.inactivo.testigo@example.com", "Password123!", role: UserRole.Ceo);
        var token = await LoginAndGetTokenAsync("ceo.inactivo.testigo@example.com", "Password123!");

        using (var scope = _factory.Services.CreateScope())
        {
            var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
            var inactiveCeo = await context.Users.SingleAsync(u => u.Email == "ceo.inactivo.testigo@example.com");
            inactiveCeo.IsActive = false;
            await context.SaveChangesAsync();
        }

        var request = new CreateUserRequest
        {
            FirstName = "Con",
            LastName = "CeoInactivoYOtroActivo",
            Email = "con.ceo.inactivo.y.otro.activo@example.com",
            Password = "Password123!",
            Role = UserRole.Advisor,
        };

        var response = await PostUserAsync(request, token);

        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);

        using var scopeAfter = _factory.Services.CreateScope();
        var contextAfter = scopeAfter.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await contextAfter.Users.AnyAsync(u => u.Email == request.Email));
    }

    [Fact]
    public async Task CreateUser_WithCeoToken_AfterCeoRemoved_ReturnsForbidden()
    {
        await SeedUserAsync("ceo.retirado@example.com", "Password123!", role: UserRole.Ceo);
        var token = await LoginAndGetTokenAsync("ceo.retirado@example.com", "Password123!");

        using (var scope = _factory.Services.CreateScope())
        {
            var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
            var ceo = await context.Users.SingleAsync(u => u.Email == "ceo.retirado@example.com");
            context.Users.Remove(ceo);
            await context.SaveChangesAsync();
        }

        var request = new CreateUserRequest
        {
            FirstName = "Despues",
            LastName = "DeRetirarCeo",
            Email = "despues.de.retirar.ceo@example.com",
            Password = "Password123!",
            Role = UserRole.Advisor,
        };

        var response = await PostUserAsync(request, token);

        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);

        using var scopeAfter = _factory.Services.CreateScope();
        var contextAfter = scopeAfter.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await contextAfter.Users.AnyAsync(u => u.Email == request.Email));
    }

    [Fact]
    public async Task CreateUser_ByCeo_CreatingAdvisor_ReturnsCreated()
    {
        await SeedUserAsync("ceo.creador@example.com", "Password123!", role: UserRole.Ceo);
        var token = await LoginAndGetTokenAsync("ceo.creador@example.com", "Password123!");

        var request = new CreateUserRequest
        {
            FirstName = "Creado",
            LastName = "PorCeo",
            Email = "creado.por.ceo@example.com",
            Password = "Password123!",
            Role = UserRole.Advisor,
        };

        var response = await PostUserAsync(request, token);

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.True(await context.Users.AnyAsync(u => u.Email == request.Email));
    }

    [Fact]
    public async Task CreateUser_ByCeo_CreatingAdvisor_DoesNotAlterExistingUsers()
    {
        await SeedUserAsync("ceo.intacto@example.com", "Password123!", role: UserRole.Ceo);
        await SeedUserAsync("asesor.intacto@example.com", "Password123!", role: UserRole.Advisor);
        var token = await LoginAndGetTokenAsync("ceo.intacto@example.com", "Password123!");

        var request = new CreateUserRequest
        {
            FirstName = "Nuevo",
            LastName = "Asesor",
            Email = "nuevo.asesor@example.com",
            Password = "Password123!",
            Role = UserRole.Advisor,
        };

        var response = await PostUserAsync(request, token);

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var advisor = await context.Users.SingleAsync(u => u.Email == "asesor.intacto@example.com");
        Assert.Equal(UserRole.Advisor, advisor.Role);
    }

    [Fact]
    public async Task CreateUser_ByCeo_CreatingCeo_ReturnsCreated()
    {
        await SeedUserAsync("ceo.delegante@example.com", "Password123!", role: UserRole.Ceo);
        var token = await LoginAndGetTokenAsync("ceo.delegante@example.com", "Password123!");

        var request = new CreateUserRequest
        {
            FirstName = "Segundo",
            LastName = "Ceo",
            Email = "segundo.ceo@example.com",
            Password = "Password123!",
            Role = UserRole.Ceo,
        };

        var response = await PostUserAsync(request, token);

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var user = await context.Users.SingleAsync(u => u.Email == request.Email);
        Assert.Equal(UserRole.Ceo, user.Role);
    }

    [Fact]
    public async Task Users_UpdateEndpoint_DoesNotExist()
    {
        var client = _factory.CreateClient();

        var response = await client.PutAsJsonAsync(
            $"/api/users/{Guid.NewGuid()}",
            new { role = UserRole.Ceo });

        Assert.True(
            response.StatusCode == HttpStatusCode.NotFound ||
            response.StatusCode == HttpStatusCode.MethodNotAllowed);
    }

    [Fact]
    public async Task GetUsers_WithNonCeoToken_ReturnsOk()
    {
        await SeedUserAsync("asesor.listado@example.com", "Password123!", role: UserRole.Advisor);
        var token = await LoginAndGetTokenAsync("asesor.listado@example.com", "Password123!");

        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        var response = await client.GetAsync("/api/users");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    private static CreateUserRequest CreateUserRequest() => new()
    {
        FirstName = "Anonimo",
        LastName = "Crear",
        Email = "anonimo.crear@example.com",
        Password = "Password123!",
        Role = UserRole.Advisor,
    };

    private async Task<HttpResponseMessage> PostUserAsync(CreateUserRequest request, string token)
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        return await client.PostAsJsonAsync("/api/users", request);
    }

    [Fact]
    public async Task Login_ReturnsJwtWithRoleClaim()
    {
        await SeedUserAsync("jwt.rol@example.com", "Password123!", role: UserRole.Subadmin);

        var response = await _factory.CreateClient().PostAsJsonAsync(
            "/api/auth/login",
            new LoginRequest
            {
                Email = "jwt.rol@example.com",
                Password = "Password123!",
            });

        response.EnsureSuccessStatusCode();
        var result = await response.Content.ReadFromJsonAsync<LoginResponse>();
        Assert.NotNull(result);

        var handler = new JwtSecurityTokenHandler();
        var token = handler.ReadJwtToken(result!.Token);
        Assert.Contains(token.Claims, c => c.Type == "role" && c.Value == "Subadmin");
    }

    [Fact]
    public async Task RoleCheck_WithAdminRole_ReturnsOk()
    {
        await SeedUserAsync("admin.rolcheck@example.com", "Password123!", role: UserRole.Admin);
        var token = await LoginAndGetTokenAsync("admin.rolcheck@example.com", "Password123!");

        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        var response = await client.GetAsync("/api/auth/role-check");

        response.EnsureSuccessStatusCode();
    }

    [Fact]
    public async Task RoleCheck_WithNonAdminRole_ReturnsForbidden()
    {
        await SeedUserAsync("advisor.rolcheck@example.com", "Password123!", role: UserRole.Advisor);
        var token = await LoginAndGetTokenAsync("advisor.rolcheck@example.com", "Password123!");

        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        var response = await client.GetAsync("/api/auth/role-check");

        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);
    }

    [Fact]
    public async Task RoleCheck_WithoutToken_ReturnsUnauthorized()
    {
        var response = await _factory.CreateClient().GetAsync("/api/auth/role-check");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task RoleCheck_WithInvalidToken_ReturnsUnauthorized()
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", "token-invalido");

        var response = await client.GetAsync("/api/auth/role-check");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Me_WithoutToken_ReturnsUnauthorized()
    {
        var response = await _factory.CreateClient()
            .GetAsync("/api/auth/me");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Me_WithInvalidToken_ReturnsUnauthorized()
    {
        var client = _factory.CreateClient();

        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue(
                "Bearer",
                "token-invalido");

        var response = await client.GetAsync("/api/auth/me");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Me_WithValidToken_ReturnsUserData()
    {
        var user = await SeedUserAsync(
            "me.usuario@example.com",
            "Password123!",
            role: UserRole.Admin);

        var token = await LoginAndGetTokenAsync(
            "me.usuario@example.com",
            "Password123!");

        var client = _factory.CreateClient();

        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue(
                "Bearer",
                token);

        var response = await client.GetAsync("/api/auth/me");

        response.EnsureSuccessStatusCode();

        var result =
            await response.Content.ReadFromJsonAsync<CurrentUserResponse>();

        Assert.NotNull(result);
        Assert.Equal(user.Id, result!.Id);
        Assert.Equal(user.FirstName, result.FirstName);
        Assert.Equal(user.LastName, result.LastName);
        Assert.Equal(user.Email, result.Email);
        Assert.Equal(user.Role.ToString(), result.Role);
    }

    [Fact]
    public async Task Me_WithValidToken_WhenUserDoesNotExist_ReturnsNotFound()
    {
        var user = await SeedUserAsync(
            "me.usuario.noexiste@example.com",
            "Password123!",
            role: UserRole.Admin);

        var token = await LoginAndGetTokenAsync(
            "me.usuario.noexiste@example.com",
            "Password123!");

        using (var scope = _factory.Services.CreateScope())
        {
            var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();

            context.Users.Remove(user);
            await context.SaveChangesAsync();
        }

        var client = _factory.CreateClient();

        client.DefaultRequestHeaders.Authorization =
            new System.Net.Http.Headers.AuthenticationHeaderValue(
                "Bearer",
                token);

        var response = await client.GetAsync("/api/auth/me");

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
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