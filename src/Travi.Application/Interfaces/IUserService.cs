using Travi.Application.DTOs.Users;

namespace Travi.Application.Interfaces;

public interface IUserService
{
    Task<List<string>> GetUsersAsync();

    Task<Guid> CreateUserAsync(CreateUserRequest request);
}