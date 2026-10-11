using Travi.Application.DTOs;
using Travi.Application.DTOs.Properties;

namespace Travi.Application.Interfaces;

public interface IPropertyService
{
    Task<PagedResult<PropertyListItemResponse>> GetPropertiesAsync(PropertyQuery query);
    Task<PropertyResponse?> GetPropertyByIdAsync(Guid id);
    Task<CreatePropertyResult> CreatePropertyAsync(CreatePropertyRequest request);
}