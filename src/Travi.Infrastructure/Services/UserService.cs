using Microsoft.EntityFrameworkCore;
using Travi.Application.DTOs.Auth;
using Travi.Application.DTOs.Users;
using Travi.Application.Interfaces;
using Travi.Domain.Entities;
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
    public async Task<Guid> CreateUserAsync(CreateUserRequest request)
    {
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
        return user.Id;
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