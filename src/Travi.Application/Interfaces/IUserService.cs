using Travi.Application.DTOs.Auth;
using Travi.Application.DTOs.Users;

namespace Travi.Application.Interfaces;

public interface IUserService
{
    Task<List<string>> GetUsersAsync();

    Task<Guid> CreateUserAsync(CreateUserRequest request);
    Task<CurrentUserResponse?> GetByIdAsync(Guid userId);
}