using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Travi.Application.DTOs.Users;
using Travi.Application.Interfaces;
using Travi.Domain.Entities;
using Travi.Domain.Enums;
using Travi.Infrastructure.Data;
using Travi.Infrastructure.Security;

namespace Travi.API.Tests;

public class UserServiceTests
{
    private readonly TraviApiFactory _factory = new();

    [Fact]
    public async Task CreateUser_WhenNoCeoExists_ReportsCeoNotConfigured()
    {
        var requester = await SeedUserAsync("asesor.sin.ceo@example.com", "Password123!", role: UserRole.Advisor);

        var result = await CreateUserAsync("nuevo.sin.ceo@example.com", requester.Id);

        Assert.True(result.CeoNotConfigured);
        Assert.False(result.CeoInactive);
        Assert.False(result.RequesterNotAuthorized);
        Assert.Null(result.UserId);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Users.AnyAsync(u => u.Email == "nuevo.sin.ceo@example.com"));
    }

    [Fact]
    public async Task CreateUser_WhenNoCeoExists_AndRequesterIsUnknown_ReportsCeoNotConfigured()
    {
        var result = await CreateUserAsync("sin.ceo.ni.solicitante@example.com", Guid.NewGuid());

        Assert.True(result.CeoNotConfigured);
        Assert.False(result.CeoInactive);
        Assert.False(result.RequesterNotAuthorized);
        Assert.Null(result.UserId);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await context.Users.AnyAsync(u => u.Email == "sin.ceo.ni.solicitante@example.com"));
        Assert.False(await context.Users.AnyAsync(u => u.Role == UserRole.Ceo));
    }

    [Fact]
    public async Task CreateUser_WhenOnlyCeoIsInactive_ReportsCeoInactiveAndNotConfigured()
    {
        var ceo = await SeedUserAsync("ceo.unico.inactivo@example.com", "Password123!", role: UserRole.Ceo);

        using (var scope = _factory.Services.CreateScope())
        {
            var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
            var stored = await context.Users.SingleAsync(u => u.Email == "ceo.unico.inactivo@example.com");
            stored.IsActive = false;
            await context.SaveChangesAsync();
        }

        var result = await CreateUserAsync("nuevo.con.ceo.inactivo@example.com", ceo.Id);

        Assert.False(result.CeoNotConfigured);
        Assert.True(result.CeoInactive);
        Assert.Null(result.UserId);

        using var scopeAfter = _factory.Services.CreateScope();
        var contextAfter = scopeAfter.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await contextAfter.Users.AnyAsync(u => u.Email == "nuevo.con.ceo.inactivo@example.com"));
    }

    [Fact]
    public async Task CreateUser_WhenActiveCeoExists_CreatesUser()
    {
        var ceo = await SeedUserAsync("ceo.activo@example.com", "Password123!", role: UserRole.Ceo);

        var result = await CreateUserAsync("nuevo.con.ceo.activo@example.com", ceo.Id);

        Assert.False(result.CeoNotConfigured);
        Assert.False(result.CeoInactive);
        Assert.False(result.RequesterNotAuthorized);
        Assert.NotNull(result.UserId);

        using var scope = _factory.Services.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
        var user = await context.Users.SingleAsync(u => u.Email == "nuevo.con.ceo.activo@example.com");
        Assert.Equal(UserRole.Advisor, user.Role);
    }

    [Fact]
    public async Task CreateUser_WhenRequesterIsInactiveAndAnotherCeoIsActive_ReportsRequesterNotAuthorized()
    {
        var activeCeo = await SeedUserAsync("ceo.activo.otro@example.com", "Password123!", role: UserRole.Ceo);
        var inactiveCeo = await SeedUserAsync("ceo.inactivo.otro@example.com", "Password123!", role: UserRole.Ceo);

        using (var scope = _factory.Services.CreateScope())
        {
            var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
            var stored = await context.Users.SingleAsync(u => u.Email == "ceo.inactivo.otro@example.com");
            stored.IsActive = false;
            await context.SaveChangesAsync();
        }

        var result = await CreateUserAsync("nuevo.con.ceo.inactivo.otro@example.com", inactiveCeo.Id);

        Assert.False(result.CeoNotConfigured);
        Assert.False(result.CeoInactive);
        Assert.True(result.RequesterNotAuthorized);
        Assert.Null(result.UserId);

        using var scopeAfter = _factory.Services.CreateScope();
        var contextAfter = scopeAfter.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await contextAfter.Users.AnyAsync(u => u.Email == "nuevo.con.ceo.inactivo.otro@example.com"));
        Assert.True(activeCeo.IsActive);
    }

    [Fact]
    public async Task CreateUser_WhenRequesterIsNotCeo_ReportsRequesterNotAuthorized()
    {
        var activeCeo = await SeedUserAsync("ceo.activo.ajeno@example.com", "Password123!", role: UserRole.Ceo);
        var admin = await SeedUserAsync("admin.no.ceo@example.com", "Password123!", role: UserRole.Admin);

        var result = await CreateUserAsync("nuevo.por.admin@example.com", admin.Id);

        Assert.False(result.CeoNotConfigured);
        Assert.False(result.CeoInactive);
        Assert.True(result.RequesterNotAuthorized);
        Assert.Null(result.UserId);

        using var scopeAfter = _factory.Services.CreateScope();
        var contextAfter = scopeAfter.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await contextAfter.Users.AnyAsync(u => u.Email == "nuevo.por.admin@example.com"));
        Assert.True(activeCeo.IsActive);
    }

    [Fact]
    public async Task CreateUser_WhenRequesterWasRemoved_ReportsRequesterNotAuthorized()
    {
        var activeCeo = await SeedUserAsync("ceo.activo.retirado@example.com", "Password123!", role: UserRole.Ceo);
        var removedCeo = await SeedUserAsync("ceo.retirado@example.com", "Password123!", role: UserRole.Ceo);

        using (var scope = _factory.Services.CreateScope())
        {
            var context = scope.ServiceProvider.GetRequiredService<TraviDbContext>();
            context.Users.Remove(removedCeo);
            await context.SaveChangesAsync();
        }

        var result = await CreateUserAsync("nuevo.por.ceo.retirado@example.com", removedCeo.Id);

        Assert.False(result.CeoNotConfigured);
        Assert.False(result.CeoInactive);
        Assert.True(result.RequesterNotAuthorized);
        Assert.Null(result.UserId);

        using var scopeAfter = _factory.Services.CreateScope();
        var contextAfter = scopeAfter.ServiceProvider.GetRequiredService<TraviDbContext>();
        Assert.False(await contextAfter.Users.AnyAsync(u => u.Email == "nuevo.por.ceo.retirado@example.com"));
        Assert.True(activeCeo.IsActive);
    }

    private async Task<CreateUserResult> CreateUserAsync(string email, Guid requesterId)
    {
        using var scope = _factory.Services.CreateScope();
        var userService = scope.ServiceProvider.GetRequiredService<IUserService>();

        return await userService.CreateUserAsync(new CreateUserRequest
        {
            FirstName = "Nuevo",
            LastName = "Usuario",
            Email = email,
            Password = "Password123!",
            Role = UserRole.Advisor,
        }, requesterId);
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
