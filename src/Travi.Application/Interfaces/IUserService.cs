using Travi.Application.DTOs.Auth;
using Travi.Application.DTOs.Users;

namespace Travi.Application.Interfaces;

public interface IUserService
{
    Task<List<string>> GetUsersAsync();

    /// <summary>
    /// Crea un usuario. Solo puede invocarla un solicitante que corresponda a
    /// una cuenta con rol <c>Ceo</c> y activa, verificado contra la base de
    /// datos.
    /// </summary>
    /// <param name="request">Datos del usuario a crear.</param>
    /// <param name="requesterId">Identificador de la cuenta que solicita la creación.</param>
    Task<CreateUserResult> CreateUserAsync(CreateUserRequest request, Guid requesterId);
    Task<CurrentUserResponse?> GetByIdAsync(Guid userId);
}