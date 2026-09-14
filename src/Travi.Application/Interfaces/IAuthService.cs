using Travi.Application.DTOs.Auth;

namespace Travi.Application.Interfaces;

public interface IAuthService
{
    Task<LoginResponse?> LoginAsync(LoginRequest request);
}
