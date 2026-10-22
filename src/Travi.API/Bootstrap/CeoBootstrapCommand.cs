using System.Data.Common;
using System.Net.Sockets;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using Travi.Application.DTOs.Users;
using Travi.Application.Interfaces;
using Travi.Infrastructure.Data;
using Travi.Infrastructure.Security;
using Travi.Infrastructure.Services;

namespace Travi.API.Bootstrap;

/// <summary>
/// Comando local de configuración inicial del CEO.
/// No expone ningún endpoint HTTP: solo responde a la invocación explícita
/// <c>--bootstrap-ceo</c> desde la consola del servidor.
///
/// Uso:
///   TRAVI_CEO_EMAIL=... TRAVI_CEO_PASSWORD=... \
///   dotnet run --project src/Travi.API -- --bootstrap-ceo
///
/// Variables de entorno:
///   TRAVI_CEO_EMAIL        obligatorio, correo de la cuenta CEO.
///   TRAVI_CEO_PASSWORD     obligatorio, contraseña de la cuenta CEO.
///   TRAVI_CEO_FIRST_NAME   opcional, por defecto "CEO".
///   TRAVI_CEO_LAST_NAME    opcional, por defecto "Principal".
///
/// Códigos de salida:
///   0  la cuenta CEO se creó.
///   1  error inesperado.
///   2  variables de entorno ausentes o inválidas.
///   3  ya existe una cuenta con rol Ceo.
///   4  el correo indicado ya está registrado.
///   5  no se pudo conectar con la base de datos.
///   6  falta de configuración de la cadena de conexión o error de la base de datos.
/// </summary>
public sealed class CeoBootstrapCommand
{
    public const string Trigger = "--bootstrap-ceo";

    public const int ExitSuccess = 0;
    public const int ExitUnexpectedError = 1;
    public const int ExitInvalidInput = 2;
    public const int ExitCeoAlreadyConfigured = 3;
    public const int ExitEmailAlreadyExists = 4;
    public const int ExitConnectionFailure = 5;
    public const int ExitDatabaseError = 6;

    private readonly Func<IConfiguration, ICeoBootstrapDatabase> _databaseFactory;

    public CeoBootstrapCommand()
        : this(PostgresCeoBootstrapDatabase.FromConfiguration)
    {
    }

    public CeoBootstrapCommand(Func<IConfiguration, ICeoBootstrapDatabase> databaseFactory)
    {
        _databaseFactory = databaseFactory;
    }

    public static bool IsRequested(string[] args)
    {
        return args.Any(arg => IsTrigger(arg));
    }

    private static bool IsTrigger(string arg)
    {
        return string.Equals(arg, Trigger, StringComparison.OrdinalIgnoreCase);
    }

    public async Task<int> RunAsync(string[] args)
    {
        var email = Environment.GetEnvironmentVariable("TRAVI_CEO_EMAIL");
        var password = Environment.GetEnvironmentVariable("TRAVI_CEO_PASSWORD");
        var firstName = Environment.GetEnvironmentVariable("TRAVI_CEO_FIRST_NAME");
        var lastName = Environment.GetEnvironmentVariable("TRAVI_CEO_LAST_NAME");

        if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(password))
        {
            Console.Error.WriteLine(
                "Faltan las variables de entorno TRAVI_CEO_EMAIL y TRAVI_CEO_PASSWORD.");
            return ExitInvalidInput;
        }

        if (password.Length < 8)
        {
            Console.Error.WriteLine("TRAVI_CEO_PASSWORD debe tener al menos 8 caracteres.");
            return ExitInvalidInput;
        }

        var builder = Host.CreateApplicationBuilder(
            args.Where(arg => !IsTrigger(arg)).ToArray());

        // El comando muestra sus propios mensajes. El registro de Entity
        // Framework incluye sentencias SQL y rastreos de pila que no aportan
        // información al operador y que pueden incluir detalles internos.
        builder.Logging.AddFilter("Microsoft.EntityFrameworkCore", LogLevel.Critical);

        var database = _databaseFactory(builder.Configuration);

        if (!database.IsConnectionStringConfigured)
        {
            Console.Error.WriteLine(
                "Error de configuración: falta la cadena de conexión 'ConnectionStrings:TraviDb'. "
                + "Revise la configuración de la aplicación.");
            return ExitDatabaseError;
        }

        builder.Services.AddDbContext<TraviDbContext>(options => database.Configure(options));

        builder.Services.AddScoped<PasswordService>();
        builder.Services.AddScoped<IInitialCeoBootstrapper, InitialCeoBootstrapper>();

        using var host = builder.Build();
        using var scope = host.Services.CreateScope();

        var target = database.DescribeTarget();
        if (!string.IsNullOrWhiteSpace(target))
        {
            Console.WriteLine($"Base de datos destino: {target}");
        }

        try
        {
            var bootstrapper = scope.ServiceProvider.GetRequiredService<IInitialCeoBootstrapper>();

            var result = await bootstrapper.RunAsync(new InitialCeoRequest
            {
                FirstName = string.IsNullOrWhiteSpace(firstName) ? "CEO" : firstName,
                LastName = string.IsNullOrWhiteSpace(lastName) ? "Principal" : lastName,
                Email = email,
                Password = password,
            });

            if (result.CeoAlreadyConfigured)
            {
                Console.Error.WriteLine(
                    "Ya existe una cuenta con rol Ceo. No se realizó ningún cambio.");
                return ExitCeoAlreadyConfigured;
            }

            if (result.EmailAlreadyExists)
            {
                Console.Error.WriteLine(
                    $"El correo {email} ya está registrado. No se realizó ningún cambio.");
                return ExitEmailAlreadyExists;
            }

            Console.WriteLine($"Cuenta CEO creada. Id: {result.UserId}");
            return ExitSuccess;
        }
        catch (Exception exception)
        {
            if (IsConnectionFailure(exception))
            {
                Console.Error.WriteLine(
                    "No se pudo conectar con la base de datos. "
                    + "Revise la configuración 'ConnectionStrings:TraviDb' y que el servidor PostgreSQL esté disponible.");
                return ExitConnectionFailure;
            }

            var sqlState = FindSqlState(exception);
            if (sqlState is not null)
            {
                Console.Error.WriteLine(
                    $"La base de datos rechazó la operación (SQLSTATE {sqlState}). "
                    + "Revise el esquema y el estado de la base de datos destino.");
                return ExitDatabaseError;
            }

            Console.Error.WriteLine(
                $"Error inesperado durante la configuración inicial del CEO: {exception.GetType().Name}.");
            return ExitUnexpectedError;
        }
    }

    /// <summary>
    /// Distingue los fallos de conexión con PostgreSQL de los errores de
    /// validación de la operación. Entity Framework envuelve el error real en
    /// una excepción transitoria, por lo que se recorre la cadena de
    /// excepciones internas.
    /// </summary>
    private static bool IsConnectionFailure(Exception exception)
    {
        if (FindInChain<PostgresException>(exception))
        {
            return false;
        }

        return FindInChain<SocketException>(exception)
            || FindInChain<TimeoutException>(exception)
            || FindInChain<NpgsqlException>(exception);
    }

    private static bool FindInChain<TException>(Exception exception)
        where TException : Exception
    {
        for (var current = exception; current is not null; current = current.InnerException)
        {
            if (current is TException)
            {
                return true;
            }
        }

        return false;
    }

    private static string? FindSqlState(Exception exception)
    {
        for (var current = exception; current is not null; current = current.InnerException)
        {
            if (current is PostgresException postgresException)
            {
                return postgresException.SqlState;
            }
        }

        return null;
    }
}
