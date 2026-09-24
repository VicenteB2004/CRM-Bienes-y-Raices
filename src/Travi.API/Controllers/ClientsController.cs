using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Travi.Application.DTOs.Clients;
using Travi.Application.Interfaces;

namespace Travi.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class ClientsController : ControllerBase
{
    private readonly IClientService _clientService;

    public ClientsController(IClientService clientService)
    {
        _clientService = clientService;
    }

    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreateClientRequest request)
    {
        var userIdClaim =
            User.FindFirstValue(JwtRegisteredClaimNames.Sub)
            ?? User.FindFirstValue(ClaimTypes.NameIdentifier);

        if (!Guid.TryParse(userIdClaim, out var userId))
        {
            return Unauthorized();
        }

        var client = await _clientService.CreateClientAsync(userId, request);

        return Created($"/api/clients/{client.Id}", client);
    }

    [HttpGet]
    public async Task<IActionResult> GetClients([FromQuery] ClientQuery query)
    {
        var result = await _clientService.GetClientsAsync(query);

        return Ok(result);
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetClient(Guid id)
    {
        var client = await _clientService.GetClientByIdAsync(id);

        if (client is null)
        {
            return NotFound();
        }

        return Ok(client);
    }

    [HttpPut("{id}")]
    public async Task<IActionResult> Update(Guid id, [FromBody] UpdateClientRequest request)
    {
        var client = await _clientService.UpdateClientAsync(id, request);

        if (client is null)
        {
            return NotFound();
        }

        return Ok(client);
    }

    [HttpPut("{id}/manager")]
    public async Task<IActionResult> AssignManager(Guid id, [FromBody] AssignManagerRequest request)
    {
        var result = await _clientService.AssignManagerAsync(id, request.ManagerUserId!.Value);

        if (result.ClientNotFound)
        {
            return NotFound();
        }

        if (result.AdvisorNotFound)
        {
            return BadRequest();
        }

        return Ok(result.Client);
    }
}