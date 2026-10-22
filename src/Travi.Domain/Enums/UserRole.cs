namespace Travi.Domain.Enums;

public enum UserRole
{
    Admin,
    Subadmin,
    FranchiseLeader,
    Advisor,

    /// <summary>
    /// Rol del CEO. Es independiente de <see cref="Admin"/> y no se otorga
    /// por el hecho de ser administrador. Solo el CEO puede crear usuarios y
    /// asignar roles.
    /// </summary>
    /// <remarks>
    /// Se agrega al final del enum porque <c>Role</c> se persiste como entero:
    /// reordenar los valores alteraría el rol almacenado de los usuarios
    /// existentes.
    /// </remarks>
    Ceo,
}