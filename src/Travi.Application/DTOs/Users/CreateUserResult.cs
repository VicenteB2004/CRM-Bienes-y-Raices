namespace Travi.Application.DTOs.Users;

public class CreateUserResult
{
    /// <summary>
    /// Indica que la configuración inicial del CEO no está completa, es decir,
    /// que todavía no existe una cuenta con rol <c>Ceo</c>. Mientras sea así,
    /// la creación de usuarios permanece bloqueada.
    /// </summary>
    public bool CeoNotConfigured { get; set; }

    /// <summary>
    /// Indica que existe una cuenta con rol <c>Ceo</c>, por lo que la
    /// configuración inicial está completa, pero ninguna de esas cuentas está
    /// activa. En ese estado la creación de usuarios permanece bloqueada
    /// hasta que el CEO vuelva a estar activo.
    /// </summary>
    public bool CeoInactive { get; set; }

    /// <summary>
    /// Indica que el solicitante no corresponde a una cuenta con rol <c>Ceo</c>
    /// que esté activa. Se comprueba el estado actual de la cuenta en la base
    /// de datos, de modo que un token emitido antes de la desactivación del
    /// solicitante deja de ser suficiente para crear usuarios, aunque exista
    /// otro CEO activo en el sistema.
    /// </summary>
    public bool RequesterNotAuthorized { get; set; }

    public Guid? UserId { get; set; }
}
