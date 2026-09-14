using Microsoft.EntityFrameworkCore;
using Travi.Application.DTOs.Auth;
using Travi.Application.Interfaces;
using Travi.Infrastructure.Data;
using Travi.Infrastructure.Security;

namespace Travi.Infrastructure.Services;

public class AuthService : IAuthService
{
    private readonly TraviDbContext _context;
    private readonly PasswordService _passwordService;
    private readonly JwtTokenService _jwtTokenService;

    public AuthService(
        TraviDbContext context,
        PasswordService passwordService,
        JwtTokenService jwtTokenService)
    {
        _context = context;
        _passwordService = passwordService;
        _jwtTokenService = jwtTokenService;
    }

    public async Task<LoginResponse?> LoginAsync(LoginRequest request)
    {
        var user = await _context.Users
            .FirstOrDefaultAsync(u => u.Email.ToLower() == request.Email.ToLower());

        if (user is null || !user.IsActive)
        {
            return null;
        }

        var passwordValid = _passwordService.VerifyPassword(user, request.Password, user.PasswordHash);

        if (!passwordValid)
        {
            return null;
        }

        var (token, expiresAt) = _jwtTokenService.GenerateToken(user);

        return new LoginResponse
        {
            Token = token,
            ExpiresAt = expiresAt,
        };
    }
}
