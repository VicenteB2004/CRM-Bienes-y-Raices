using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Travi.Application.Interfaces;
using Travi.Application.DTOs.Users;
using Travi.Domain.Enums;

namespace Travi.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class UsersController : ControllerBase
{
    private readonly IUserService _userService;

    public UsersController(IUserService userService)
    {
        _userService = userService;
    }

    [HttpGet]
    [Authorize]
    public async Task<IActionResult> GetUsers()
    {
        var users = await _userService.GetUsersAsync();

        return Ok(users);
    }
    [HttpPost]
    [Authorize(Roles = nameof(UserRole.Ceo))]
    public async Task<IActionResult> CreateUser(CreateUserRequest request)
    {
        if (!TryGetRequesterId(out var requesterId))
        {
            return Forbid();
        }

        var result = await _userService.CreateUserAsync(request, requesterId);

        if (result.CeoNotConfigured || result.CeoInactive || result.RequesterNotAuthorized)
        {
            return Forbid();
        }

        return CreatedAtAction(
            nameof(GetUsers),
            new { id = result.UserId },
            new { id = result.UserId }
        );
    }

    /// <summary>
    /// Obtiene la identidad de la cuenta autenticada a partir de las
    /// notificaciones del token. El rol del token solo se usa para la
    /// comprobación de autorización previa; el estado de la cuenta se verifica
    /// después en la base de datos.
    /// </summary>
    private bool TryGetRequesterId(out Guid requesterId)
    {
        var raw = User.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? User.FindFirstValue(JwtRegisteredClaimNames.Sub);

        return Guid.TryParse(raw, out requesterId);
    }
}