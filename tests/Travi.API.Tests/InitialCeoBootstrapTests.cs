using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Travi.Application.DTOs.Auth;
using Travi.Application.DTOs.Users;
using Travi.Application.Interfaces;
using Travi.Domain.Entities;
using Travi.Domain.Enums;
using Travi.Infrastructure.Data;
using Travi.Infrastructure.Security;
using Travi.Infrastructure.Services;

namespace Travi.API.Tests;

public class InitialCeoBootstrapTests
{
    private readonly TraviApiFactory _factory = new();

    [Fact]
    public async Task Bootstrap_CreatesCeoUser()
    {
        var result = await RunBootstrapAsync("ceo.inicial@example.com", "Password123!");

        Assert.False(result.CeoAlreadyConfigured);
        Assert.False(result.EmailAlreadyExists);
        Assert.NotNull(result.UserId);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var user = await context.Users.SingleAsync(u => u.Email == "ceo.inicial@example.com");

        Assert.Equal(UserRole.Ceo, user.Role);
        Assert.True(user.IsActive);
    }

    [Fact]
    public async Task Bootstrap_CreatedUser_CanLogIn()
    {
        await RunBootstrapAsync("ceo.login@example.com", "Password123!");

        var response = await _factory.CreateClient().PostAsJsonAsync(
            "/api/auth/login",
            new LoginRequest
            {
                Email = "ceo.login@example.com",
                Password = "Password123!",
            });

        response.EnsureSuccessStatusCode();
        var login = await response.Content.ReadFromJsonAsync<LoginResponse>();
        Assert.NotNull(login);
        Assert.False(string.IsNullOrWhiteSpace(login!.Token));
    }

    [Fact]
    public async Task Bootstrap_WhenCeoAlreadyExists_DoesNothing()
    {
        await SeedUserAsync("ceo.previo@example.com", "Password123!", role: UserRole.Ceo);

        var result = await RunBootstrapAsync("ceo.nuevo@example.com", "Password123!");

        Assert.True(result.CeoAlreadyConfigured);
        Assert.Null(result.UserId);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Users.AnyAsync(u => u.Email == "ceo.nuevo@example.com"));
        Assert.Equal(1, await context.Users.CountAsync(u => u.Role == UserRole.Ceo));
    }

    [Fact]
    public async Task Bootstrap_WhenCeoIsInactive_DoesNotCreateAnotherCeo()
    {
        await SeedUserAsync("ceo.inactivo.bootstrap@example.com", "Password123!", role: UserRole.Ceo);

        using (var scope = _factory.Services.CreateScope())
        {
            var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
            var ceo = await context.Users.SingleAsync(u => u.Email == "ceo.inactivo.bootstrap@example.com");
            ceo.IsActive = false;
            await context.SaveChangesAsync();
        }

        var result = await RunBootstrapAsync("ceo.nuevo.bootstrap@example.com", "Password123!");

        Assert.True(result.CeoAlreadyConfigured);
        Assert.False(result.EmailAlreadyExists);
        Assert.Null(result.UserId);

        using var scopeAfter = _factory.Services.CreateScope();
        var contextAfter = scopeAfter.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await contextAfter.Users.AnyAsync(u => u.Email == "ceo.nuevo.bootstrap@example.com"));
        Assert.Equal(1, await contextAfter.Users.CountAsync(u => u.Role == UserRole.Ceo));
        var existing = await contextAfter.Users.SingleAsync(u => u.Role == UserRole.Ceo);
        Assert.False(existing.IsActive);
    }

    [Fact]
    public async Task Bootstrap_WhenEmailAlreadyExists_DoesNothing()
    {
        await SeedUserAsync("asesor.existente@example.com", "Password123!", role: UserRole.Advisor);

        var result = await RunBootstrapAsync("asesor.existente@example.com", "Password123!");

        Assert.True(result.EmailAlreadyExists);
        Assert.Null(result.UserId);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var user = await context.Users.SingleAsync(u => u.Email == "asesor.existente@example.com");
        Assert.Equal(UserRole.Advisor, user.Role);
        Assert.False(await context.Users.AnyAsync(u => u.Role == UserRole.Ceo));
    }

    [Fact]
    public async Task Bootstrap_AfterConfiguration_CeoCanCreateUsers()
    {
        await RunBootstrapAsync("ceo.creador@example.com", "Password123!");

        var token = await LoginAndGetTokenAsync("ceo.creador@example.com", "Password123!");

        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);

        var response = await client.PostAsJsonAsync(
            "/api/users",
            new CreateUserRequest
            {
                FirstName = "Nuevo",
                LastName = "Asesor",
                Email = "asesor.creado@example.com",
                Password = "Password123!",
                Role = UserRole.Advisor,
            });

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
    }

    [Fact]
    public async Task Bootstrap_IsNotReachableOverHttp()
    {
        var client = _factory.CreateClient();

        var response = await client.PostAsJsonAsync(
            "/bootstrap-ceo",
            new { email = "ceo.indeseado@example.com", password = "Password123!" });

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Users.AnyAsync(u => u.Email == "ceo.indeseado@example.com"));
    }

    [Fact]
    public void Bootstrapper_IsNotRegisteredInTheApiContainer()
    {
        using var scope = _factory.Services.CreateScope();

        Assert.Null(scope.ServiceProvider.GetService<IInitialCeoBootstrapper>());
    }

    private async Task<InitialCeoResult> RunBootstrapAsync(string email, string password)
    {
        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var passwordService = scope.ServiceProvider.GetRequiredService<PasswordService>();

        // El bootstrapper se registra solo en el host de la CLI, no en el
        // contenedor que atiende solicitudes HTTP.
        var bootstrapper = new InitialCeoBootstrapper(context, passwordService);

        return await bootstrapper.RunAsync(new InitialCeoRequest
        {
            FirstName = "CEO",
            LastName = "Inicial",
            Email = email,
            Password = password,
        });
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

    private async Task<User> SeedUserAsync(string email, string password, UserRole role)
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
            IsActive = true,
            Role = role,
        };
        user.PasswordHash = passwordService.HashPassword(user, password);

        context.Users.Add(user);
        await context.SaveChangesAsync();

        return user;
    }
}
