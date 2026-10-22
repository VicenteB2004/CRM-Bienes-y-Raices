using Microsoft.EntityFrameworkCore;
using Travi.Application.DTOs.Auth;
using Travi.Application.DTOs.Users;
using Travi.Application.Interfaces;
using Travi.Domain.Entities;
using Travi.Domain.Enums;
using Travi.Infrastructure.Data;
using Travi.Infrastructure.Security;

namespace Travi.Infrastructure.Services;

public class UserService : IUserService
{
    private readonly TraviDbContext _context;
    private readonly PasswordService _passwordService;

    public UserService(TraviDbContext context,
        PasswordService passwordService)
    {
        _context = context;
        _passwordService = passwordService;

    }
    public async Task<List<string>> GetUsersAsync()
    {
        return await _context.Users
            .Select(user => $"{user.FirstName} {user.LastName}")
            .ToListAsync();
    }
    public async Task<CreateUserResult> CreateUserAsync(CreateUserRequest request, Guid requesterId)
    {
        if (!await IsCeoConfiguredAsync())
        {
            return new CreateUserResult { CeoNotConfigured = true };
        }

        if (!await IsActiveCeoAvailableAsync())
        {
            return new CreateUserResult { CeoInactive = true };
        }

        if (!await IsActiveCeoRequesterAsync(requesterId))
        {
            return new CreateUserResult { RequesterNotAuthorized = true };
        }

        var user = new User
        {
            Id = Guid.NewGuid(),
            FirstName = request.FirstName,
            LastName = request.LastName,
            Email = request.Email,
            Role = request.Role!.Value,
        };
        user.PasswordHash = _passwordService.HashPassword(
            null!,
            request.Password);
        _context.Users.Add(user);
        await _context.SaveChangesAsync();
        return new CreateUserResult { UserId = user.Id };
    }

    /// <summary>
    /// La configuración inicial del CEO está completa cuando existe al menos
    /// una cuenta con rol <see cref="UserRole.Ceo"/> persistida. Una cuenta
    /// CEO inactiva sigue contando como configuración completa.
    /// </summary>
    private async Task<bool> IsCeoConfiguredAsync()
    {
        return await _context.Users
            .AnyAsync(user => user.Role == UserRole.Ceo);
    }

    /// <summary>
    /// La creación de usuarios requiere un CEO activo. Si la única cuenta CEO
    /// está inactiva, la creación permanece bloqueada hasta que vuelva a
    /// estar activa.
    /// </summary>
    private async Task<bool> IsActiveCeoAvailableAsync()
    {
        return await _context.Users
            .AnyAsync(user => user.Role == UserRole.Ceo && user.IsActive);
    }

    /// <summary>
    /// Comprueba el estado actual del solicitante en la base de datos. Solo
    /// una cuenta con rol <c>Ceo</c> y activa puede crear usuarios. No basta
    /// con que exista otro CEO activo: un CEO desactivado que conserve un
    /// token emitido antes de su desactivación queda bloqueado.
    /// </summary>
    private async Task<bool> IsActiveCeoRequesterAsync(Guid requesterId)
    {
        return await _context.Users
            .AnyAsync(user =>
                user.Id == requesterId &&
                user.Role == UserRole.Ceo &&
                user.IsActive);
    }


    public async Task<CurrentUserResponse?> GetByIdAsync(Guid userId)
    {
        return await _context.Users
            .Where(user => user.Id == userId)
            .Select(user => new CurrentUserResponse
            {
                Id = user.Id,
                FirstName = user.FirstName,
                LastName = user.LastName,
                Email = user.Email,
                Role = user.Role.ToString()
            })
            .FirstOrDefaultAsync();
    }
}