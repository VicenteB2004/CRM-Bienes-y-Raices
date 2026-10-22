using Microsoft.EntityFrameworkCore;
using Travi.Application.DTOs.Users;
using Travi.Application.Interfaces;
using Travi.Domain.Entities;
using Travi.Domain.Enums;
using Travi.Infrastructure.Data;
using Travi.Infrastructure.Security;

namespace Travi.Infrastructure.Services;

/// <summary>
/// Procedimiento de configuración inicial controlada del CEO.
/// Solo se ejecuta desde el comando local <c>--bootstrap-ceo</c>, nunca a
/// través de la API HTTP. Si ya existe una cuenta con rol <c>Ceo</c> el
/// procedimiento se detiene sin modificar nada.
/// </summary>
/// <remarks>
/// Una cuenta CEO inactiva sigue contando como configuración inicial
/// completa: el bootstrap no crea una segunda cuenta CEO ni habilita una
/// nueva configuración inicial. La recuperación de una cuenta CEO inactiva
/// es un procedimiento distinto, pendiente de especificación y aprobación.
/// </remarks>
public class InitialCeoBootstrapper : IInitialCeoBootstrapper
{
    private readonly TraviDbContext _context;
    private readonly PasswordService _passwordService;

    public InitialCeoBootstrapper(TraviDbContext context, PasswordService passwordService)
    {
        _context = context;
        _passwordService = passwordService;
    }

    public async Task<InitialCeoResult> RunAsync(InitialCeoRequest request)
    {
        if (await _context.Users.AnyAsync(user => user.Role == UserRole.Ceo))
        {
            return new InitialCeoResult { CeoAlreadyConfigured = true };
        }

        var email = request.Email.Trim().ToLower();

        if (await _context.Users.AnyAsync(user => user.Email.ToLower() == email))
        {
            return new InitialCeoResult { EmailAlreadyExists = true };
        }

        var user = new User
        {
            Id = Guid.NewGuid(),
            FirstName = request.FirstName.Trim(),
            LastName = request.LastName.Trim(),
            Email = email,
            Role = UserRole.Ceo,
            IsActive = true,
            CreatedAt = DateTime.UtcNow,
        };
        user.PasswordHash = _passwordService.HashPassword(user, request.Password);

        _context.Users.Add(user);
        await _context.SaveChangesAsync();

        return new InitialCeoResult { UserId = user.Id };
    }
}
