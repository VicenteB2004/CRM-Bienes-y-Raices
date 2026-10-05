using Microsoft.EntityFrameworkCore;
using Travi.Application.DTOs;
using Travi.Application.DTOs.Properties;
using Travi.Application.Interfaces;
using Travi.Domain.Entities;
using Travi.Infrastructure.Data;

namespace Travi.Infrastructure.Services;

public class PropertyService : IPropertyService
{
    private readonly TraviDbContext _context;
    private readonly Random _random = new();

    public PropertyService(TraviDbContext context)
    {
        _context = context;
    }

    public async Task<PagedResult<PropertyListItemResponse>> GetPropertiesAsync(PropertyQuery query)
    {
        var properties = _context.Properties.AsNoTracking();

        if (!string.IsNullOrWhiteSpace(query.Search))
        {
            var search = query.Search.Trim();
            if (long.TryParse(search, out _))
            {
                properties = properties.Where(p => p.Code == search);
            }
        }

        var totalItems = await properties.CountAsync();

        var items = await properties
            .OrderBy(p => p.Code)
            .ThenBy(p => p.Id)
            .Skip((query.Page - 1) * query.PageSize)
            .Take(query.PageSize)
            .Select(p => new PropertyListItemResponse
            {
                Id = p.Id,
                Code = p.Code,
                CreatedAt = p.CreatedAt,
            })
            .ToListAsync();

        var totalPages = (int)Math.Ceiling(totalItems / (double)query.PageSize);

        return new PagedResult<PropertyListItemResponse>
        {
            Items = items,
            Page = query.Page,
            PageSize = query.PageSize,
            TotalItems = totalItems,
            TotalPages = totalPages,
        };
    }

    public async Task<PropertyResponse?> GetPropertyByIdAsync(Guid id)
    {
        var property = await _context.Properties
            .AsNoTracking()
            .FirstOrDefaultAsync(p => p.Id == id);

        return property is null ? null : MapToResponse(property);
    }

    private static PropertyResponse MapToResponse(Property property)
    {
        return new PropertyResponse
        {
            Id = property.Id,
            Code = property.Code,
            CreatedAt = property.CreatedAt,
        };
    }

    public string GenerateCode()
    {
        return GenerateCodeInternal(6);
    }

    private string GenerateCodeInternal(int length)
    {
        var min = (int)Math.Pow(10, length - 1);
        var max = (int)Math.Pow(10, length) - 1;
        var code = _random.Next(min, max).ToString();
        if (length == 6 && code.Length == 5)
        {
            code = "1" + code;
        }
        return code;
    }
}