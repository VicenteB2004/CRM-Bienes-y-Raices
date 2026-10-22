namespace Travi.Application.DTOs.Users;

public class InitialCeoResult
{
    /// <summary>
    /// Ya existe una cuenta con rol <c>Ceo</c>. El procedimiento no vuelve a
    /// ejecutarse y no modifica ningún usuario.
    /// </summary>
    public bool CeoAlreadyConfigured { get; set; }

    /// <summary>
    /// El correo indicado ya está registrado. No se crea ni se modifica ningún
    /// usuario.
    /// </summary>
    public bool EmailAlreadyExists { get; set; }

    public Guid? UserId { get; set; }
}
