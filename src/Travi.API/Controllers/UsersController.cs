using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Travi.Application.Interfaces;
using Travi.Application.DTOs.Users;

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
    public async Task<IActionResult> CreateUser(CreateUserRequest request)
    {
        var userId = await _userService.CreateUserAsync(request);

        return CreatedAtAction(
            nameof(GetUsers),
            new { id = userId },
            new { id = userId }
        );
    }
}