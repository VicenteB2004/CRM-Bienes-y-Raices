namespace Travi.API.Tests;

/// <summary>
/// Marca una prueba que necesita una instancia de PostgreSQL disponible a
/// través de la variable de entorno <c>TRAVI_TEST_POSTGRES</c> (cadena de
/// conexión de un servidor donde la prueba pueda crear y eliminar una base de
/// datos temporal). Si la variable no está definida, la prueba se marca como
/// omitida en lugar de simular una verificación.
/// </summary>
public sealed class RequiresPostgresFactAttribute : FactAttribute
{
    public const string ConnectionStringVariable = "TRAVI_TEST_POSTGRES";

    public RequiresPostgresFactAttribute()
    {
        if (string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable(ConnectionStringVariable)))
        {
            Skip = $"Requiere la variable de entorno {ConnectionStringVariable} para ejecutar la prueba contra PostgreSQL.";
        }
    }
}
