using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using Travi.Application.DTOs.Auth;
using Travi.Application.Interfaces;
using Travi.Domain.Enums;
using Travi.Infrastructure.Services;
using System.IdentityModel.Tokens.Jwt;


namespace Travi.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly IAuthService _authService;
    private readonly IUserService _userService;

    public AuthController(IAuthService authService, IUserService userService)
    {
        _authService = authService;
        _userService = userService;
    }

    [HttpPost("login")]
    public async Task<IActionResult> Login([FromBody] LoginRequest request)
    {
        var response = await _authService.LoginAsync(request);

        if (response is null)
        {
            return Unauthorized(new { message = "Credenciales inválidas." });
        }

        return Ok(response);
    }

    [HttpGet("role-check")]
    [Authorize(Roles = nameof(UserRole.Admin))]
    public IActionResult RoleCheck()
    {
        return Ok(new { message = "Acceso concedido." });
    }




    [HttpGet("me")]
    [Authorize]
    public async Task<IActionResult> Me()
    {
        var userIdClaim =
            User.FindFirstValue(JwtRegisteredClaimNames.Sub)
            ?? User.FindFirstValue(ClaimTypes.NameIdentifier);

        if (!Guid.TryParse(userIdClaim, out var userId))
        {
            return Unauthorized();
        }

        var user = await _userService.GetByIdAsync(userId);

        if (user is null)
        {
            return NotFound(new { message = "Usuario no encontrado." });
        }

        return Ok(user);
    }
}
