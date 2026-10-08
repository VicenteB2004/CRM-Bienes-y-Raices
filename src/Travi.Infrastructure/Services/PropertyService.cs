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
                Title = p.Title,
                PropertyType = p.PropertyType,
                BusinessType = p.BusinessType,
                PhysicalStatus = p.PhysicalStatus,
                Country = p.Country,
                Province = p.Province,
                City = p.City,
                Locality = p.Locality,
                Zone = p.Zone,
                PostalCode = p.PostalCode,
                Address = p.Address,
                Latitude = p.Latitude,
                Longitude = p.Longitude,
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

    public async Task<PropertyResponse> CreatePropertyAsync(CreatePropertyRequest request)
    {
        var property = new Property
        {
            Id = Guid.NewGuid(),
            Code = await GenerateUniqueCodeAsync(),
            Title = request.Title.Trim(),
            PropertyType = request.PropertyType!.Value,
            BusinessType = request.BusinessType!.Value,
            PhysicalStatus = request.PhysicalStatus!.Value,
            Country = request.Country?.Trim(),
            Province = request.Province?.Trim(),
            City = request.City?.Trim(),
            Locality = request.Locality?.Trim(),
            Zone = request.Zone?.Trim(),
            PostalCode = request.PostalCode?.Trim(),
            Address = request.Address?.Trim(),
            Latitude = request.Latitude,
            Longitude = request.Longitude,
            CreatedAt = DateTime.UtcNow,
        };

        _context.Properties.Add(property);
        await _context.SaveChangesAsync();

        return MapToResponse(property);
    }

    private static PropertyResponse MapToResponse(Property property)
    {
        return new PropertyResponse
        {
            Id = property.Id,
            Code = property.Code,
            Title = property.Title,
            PropertyType = property.PropertyType,
            BusinessType = property.BusinessType,
            PhysicalStatus = property.PhysicalStatus,
            Country = property.Country,
            Province = property.Province,
            City = property.City,
            Locality = property.Locality,
            Zone = property.Zone,
            PostalCode = property.PostalCode,
            Address = property.Address,
            Latitude = property.Latitude,
            Longitude = property.Longitude,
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

    private async Task<string> GenerateUniqueCodeAsync()
    {
        for (int i = 0; i < 10; i++)
        {
            var code = GenerateCode();
            if (!await _context.Properties.AnyAsync(p => p.Code == code))
            {
                return code;
            }
        }
        var fallbackCode = GenerateCode();
        while (await _context.Properties.AnyAsync(p => p.Code == fallbackCode))
        {
            fallbackCode = GenerateCode();
        }
        return fallbackCode;
    }
}
