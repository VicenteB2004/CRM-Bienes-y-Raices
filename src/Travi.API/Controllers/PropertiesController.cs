using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Travi.Application.DTOs.Properties;
using Travi.Application.Interfaces;

namespace Travi.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class PropertiesController : ControllerBase
{
    private readonly IPropertyService _propertyService;

    public PropertiesController(IPropertyService propertyService)
    {
        _propertyService = propertyService;
    }

    [HttpGet]
    public async Task<IActionResult> GetProperties([FromQuery] PropertyQuery query)
    {
        var result = await _propertyService.GetPropertiesAsync(query);

        return Ok(result);
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetProperty(Guid id)
    {
        var property = await _propertyService.GetPropertyByIdAsync(id);

        if (property is null)
        {
            return NotFound();
        }

        return Ok(property);
    }

    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreatePropertyRequest request)
    {
        var result = await _propertyService.CreatePropertyAsync(request);

        if (result.InvalidBusinessTypes || result.InvalidFeatures)
        {
            return BadRequest();
        }

        return Created($"/api/properties/{result.Property!.Id}", result.Property);
    }
}