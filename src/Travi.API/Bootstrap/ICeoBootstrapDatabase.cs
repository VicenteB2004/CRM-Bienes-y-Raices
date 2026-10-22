using Microsoft.EntityFrameworkCore;

namespace Travi.API.Bootstrap;

/// <summary>
/// Base de datos que utiliza el comando de configuración inicial del CEO.
/// La existencia de esta abstracción permite ejecutar el comando completo
/// contra una base de datos aislada en las pruebas, sin alterar el flujo de
/// validación de argumentos, mensajes y códigos de salida.
/// </summary>
public interface ICeoBootstrapDatabase
{
    /// <summary>
    /// Indica si la cadena de conexión está configurada. Devuelve <c>false</c>
    /// cuando falta o está vacía, sin intentar conectar con la base de datos.
    /// </summary>
    bool IsConnectionStringConfigured { get; }

    /// <summary>
    /// Configura el acceso a la base de datos.
    /// </summary>
    void Configure(DbContextOptionsBuilder optionsBuilder);

    /// <summary>
    /// Descripción del destino, apta para mostrarse al operador. No debe
    /// incluir contraseñas, cadenas de conexión completas ni otros secretos.
    /// Devuelve <c>null</c> cuando el destino no puede describirse.
    /// </summary>
    string? DescribeTarget();
}
