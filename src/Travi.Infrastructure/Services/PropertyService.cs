using Microsoft.EntityFrameworkCore;
using Travi.Application.DTOs;
using Travi.Application.DTOs.Properties;
using Travi.Application.Interfaces;
using Travi.Domain.Entities;
using Travi.Domain.Enums;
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
            var search = query.Search.Trim().ToLower();

            properties = properties.Where(p =>
                p.Code.ToLower().Contains(search) ||
                p.Title.ToLower().Contains(search) ||
                (p.Address != null && p.Address.ToLower().Contains(search)) ||
                (p.City != null && p.City.ToLower().Contains(search)));
        }

        var totalItems = await properties.CountAsync();

        var pageItems = await properties
            .Include(p => p.PropertyFeatures)
            .ThenInclude(pf => pf.Feature)
            .Include(p => p.PropertyBusinessTypes)
            .OrderBy(p => p.Code)
            .ThenBy(p => p.Id)
            .Skip((query.Page - 1) * query.PageSize)
            .Take(query.PageSize)
            .ToListAsync();

        var items = pageItems.Select(MapToList).ToList();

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
            .Include(p => p.PropertyFeatures)
            .ThenInclude(pf => pf.Feature)
            .Include(p => p.PropertyBusinessTypes)
            .FirstOrDefaultAsync(p => p.Id == id);

        return property is null ? null : MapToResponse(property);
    }

    public async Task<CreatePropertyResult> CreatePropertyAsync(CreatePropertyRequest request)
    {
        var businessTypes = request.BusinessTypes?.Distinct().ToList();

        if (businessTypes is null || businessTypes.Count == 0)
        {
            return new CreatePropertyResult { InvalidBusinessTypes = true };
        }

        if (request.BusinessTypes!.Count != businessTypes.Count)
        {
            return new CreatePropertyResult { InvalidBusinessTypes = true };
        }

        var allowedBusinessTypes = new List<BusinessType>
        {
            BusinessType.Vender,
            BusinessType.Alquiler,
            BusinessType.Permutar,
        };

        if (businessTypes.Any(b => !allowedBusinessTypes.Contains(b)))
        {
            return new CreatePropertyResult { InvalidBusinessTypes = true };
        }

        var featureIds = request.FeatureIds?.Distinct().ToList() ?? new List<Guid>();

        if (request.FeatureIds is not null && featureIds.Count != request.FeatureIds.Count)
        {
            return new CreatePropertyResult { InvalidFeatures = true };
        }

        List<Feature> features = new();
        if (featureIds.Count > 0)
        {
            features = await _context.Features
                .Where(f => featureIds.Contains(f.Id))
                .ToListAsync();

            if (features.Count != featureIds.Count)
            {
                return new CreatePropertyResult { InvalidFeatures = true };
            }
        }

        var property = new Property
        {
            Id = Guid.NewGuid(),
            Code = await GenerateUniqueCodeAsync(),
            Title = request.Title.Trim(),
            PropertyType = request.PropertyType!.Value,
            Availability = request.Availability ?? PropertyAvailability.Disponible,
            Label = request.Label ?? PropertyLabel.Ninguno,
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
            OfficialIdentifier = request.OfficialIdentifier?.Trim(),
            YearBuilt = request.YearBuilt,
            Bedrooms = request.Bedrooms,
            Bathrooms = request.Bathrooms,
            HalfBathrooms = request.HalfBathrooms,
            Garages = request.Garages,
            Floor = request.Floor,
            PrivateArea = request.PrivateArea,
            BuiltArea = request.BuiltArea,
            TotalArea = request.TotalArea,
            AreaUnit = request.AreaUnit,
            CreatedAt = DateTime.UtcNow,
        };

        foreach (var businessType in businessTypes)
        {
            property.PropertyBusinessTypes.Add(new PropertyBusinessType
            {
                PropertyId = property.Id,
                BusinessType = businessType,
            });
        }

        foreach (var feature in features)
        {
            property.PropertyFeatures.Add(new PropertyFeature
            {
                PropertyId = property.Id,
                FeatureId = feature.Id,
                Feature = feature,
            });
        }

        _context.Properties.Add(property);
        await _context.SaveChangesAsync();

        return new CreatePropertyResult { Property = MapToResponse(property) };
    }

    private static PropertyResponse MapToResponse(Property property)
    {
        return new PropertyResponse
        {
            Id = property.Id,
            Code = property.Code,
            Title = property.Title,
            PropertyType = property.PropertyType,
            BusinessTypes = MapBusinessTypes(property),
            Availability = property.Availability,
            Label = property.Label,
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
            OfficialIdentifier = property.OfficialIdentifier,
            YearBuilt = property.YearBuilt,
            Bedrooms = property.Bedrooms,
            Bathrooms = property.Bathrooms,
            HalfBathrooms = property.HalfBathrooms,
            Garages = property.Garages,
            Floor = property.Floor,
            PrivateArea = property.PrivateArea,
            BuiltArea = property.BuiltArea,
            TotalArea = property.TotalArea,
            AreaUnit = property.AreaUnit,
            Features = MapFeatures(property),
            CreatedAt = property.CreatedAt,
        };
    }

    private static PropertyListItemResponse MapToList(Property property)
    {
        return new PropertyListItemResponse
        {
            Id = property.Id,
            Code = property.Code,
            Title = property.Title,
            PropertyType = property.PropertyType,
            BusinessTypes = MapBusinessTypes(property),
            Availability = property.Availability,
            Label = property.Label,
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
            OfficialIdentifier = property.OfficialIdentifier,
            YearBuilt = property.YearBuilt,
            Bedrooms = property.Bedrooms,
            Bathrooms = property.Bathrooms,
            HalfBathrooms = property.HalfBathrooms,
            Garages = property.Garages,
            Floor = property.Floor,
            PrivateArea = property.PrivateArea,
            BuiltArea = property.BuiltArea,
            TotalArea = property.TotalArea,
            AreaUnit = property.AreaUnit,
            Features = MapFeatures(property),
            CreatedAt = property.CreatedAt,
        };
    }

    private static List<BusinessType> MapBusinessTypes(Property property)
    {
        return property.PropertyBusinessTypes
            .Select(pbt => pbt.BusinessType)
            .OrderBy(b => b)
            .ToList();
    }

    private static List<FeatureResponse> MapFeatures(Property property)
    {
        return property.PropertyFeatures
            .Select(pf => new FeatureResponse
            {
                Id = pf.Feature.Id,
                Name = pf.Feature.Name,
                Category = pf.Feature.Category,
            })
            .OrderBy(f => f.Name)
            .ToList();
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
