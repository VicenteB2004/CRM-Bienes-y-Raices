using Microsoft.EntityFrameworkCore;
using Travi.Application.Interfaces;
using Travi.Infrastructure.Data;
using Travi.Application.DTOs.Users;
using Travi.Domain.Entities;

namespace Travi.Infrastructure.Services;

public class UserService : IUserService
{
    private readonly TraviDbContext _context;

    public UserService(TraviDbContext context)
    {
        _context = context;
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
            Email = request.Email
        };

        _context.Users.Add(user);

        await _context.SaveChangesAsync();

        return user.Id;
    }
}