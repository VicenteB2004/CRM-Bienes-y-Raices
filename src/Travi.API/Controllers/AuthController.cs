using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Travi.Application.DTOs.Auth;
using Travi.Application.Interfaces;
using Travi.Domain.Enums;

namespace Travi.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly IAuthService _authService;

    public AuthController(IAuthService authService)
    {
        _authService = authService;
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
}
