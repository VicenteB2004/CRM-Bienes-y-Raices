using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace Travi.API.Bootstrap;

/// <summary>
/// Destino PostgreSQL del comando de configuración inicial del CEO.
/// Resuelve la cadena de conexión desde la configuración de la aplicación y
/// solo expone datos no sensibles del destino.
/// </summary>
public sealed class PostgresCeoBootstrapDatabase : ICeoBootstrapDatabase
{
    private readonly string? _connectionString;

    public PostgresCeoBootstrapDatabase(string? connectionString)
    {
        _connectionString = connectionString;
    }

    public bool IsConnectionStringConfigured => !string.IsNullOrWhiteSpace(_connectionString);

    /// <summary>
    /// Lee la cadena de conexión <c>ConnectionStrings:TraviDb</c> de la
    /// configuración de la aplicación.
    /// </summary>
    public static PostgresCeoBootstrapDatabase FromConfiguration(IConfiguration configuration)
    {
        return new PostgresCeoBootstrapDatabase(
            configuration.GetConnectionString("TraviDb"));
    }

    public void Configure(DbContextOptionsBuilder optionsBuilder)
    {
        if (string.IsNullOrWhiteSpace(_connectionString))
        {
            throw new InvalidOperationException(
                "Falta la cadena de conexión 'ConnectionStrings:TraviDb'.");
        }

        optionsBuilder.UseNpgsql(_connectionString);
    }

    public string? DescribeTarget()
    {
        if (string.IsNullOrWhiteSpace(_connectionString))
        {
            return null;
        }

        try
        {
            var parsed = new NpgsqlConnectionStringBuilder(_connectionString);

            return $"host={parsed.Host}; puerto={parsed.Port}; base de datos={parsed.Database}";
        }
        catch (ArgumentException)
        {
            return null;
        }
    }
}
