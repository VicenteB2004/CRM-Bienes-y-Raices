using Microsoft.EntityFrameworkCore;
using Npgsql;
using Travi.API.Bootstrap;
using Travi.Domain.Entities;
using Travi.Domain.Enums;
using Travi.Infrastructure.Data;

namespace Travi.API.Tests;

/// <summary>
/// Pruebas del comando de configuración inicial contra un PostgreSQL real,
/// aislado del resto: cada prueba crea una base de datos temporal propia y la
/// elimina al terminar. Nunca se ejecutan contra <c>travi_db</c>.
///
/// Requiere la variable de entorno <c>TRAVI_TEST_POSTGRES</c> con la cadena
/// de conexión de un servidor PostgreSQL donde se puedan crear bases de
/// datos. Sin esa variable las pruebas se marcan como omitidas.
/// </summary>
[Collection("CLI")]
public class CeoBootstrapPostgresTests : IAsyncLifetime
{
    private readonly string _serverConnectionString =
        Environment.GetEnvironmentVariable(RequiresPostgresFactAttribute.ConnectionStringVariable) ?? string.Empty;

    private string _databaseName = string.Empty;
    private string _databaseConnectionString = string.Empty;

    public async Task InitializeAsync()
    {
        if (string.IsNullOrWhiteSpace(_serverConnectionString))
        {
            return;
        }

        _databaseName = $"travi_bootstrap_test_{Guid.NewGuid():N}";
        _databaseConnectionString = new NpgsqlConnectionStringBuilder(_serverConnectionString)
        {
            Database = _databaseName,
        }.ConnectionString;

        await using (var connection = new NpgsqlConnection(_serverConnectionString))
        {
            await connection.OpenAsync();
            await using var command = connection.CreateCommand();
            command.CommandText = $"CREATE DATABASE \"{_databaseName}\"";
            await command.ExecuteNonQueryAsync();
        }

        var options = new DbContextOptionsBuilder<TraviDbContext>()
            .UseNpgsql(_databaseConnectionString)
            .Options;

        await using var context = new TraviDbContext(options);
        await context.Database.MigrateAsync();
    }

    public async Task DisposeAsync()
    {
        if (string.IsNullOrWhiteSpace(_databaseName))
        {
            return;
        }

        NpgsqlConnection.ClearAllPools();

        await using var connection = new NpgsqlConnection(_serverConnectionString);
        await connection.OpenAsync();
        await using var command = connection.CreateCommand();
        command.CommandText = $"DROP DATABASE IF EXISTS \"{_databaseName}\" WITH (FORCE)";
        await command.ExecuteNonQueryAsync();
    }

    [RequiresPostgresFact]
    public async Task RunAsync_CreatesCeoUser_AndDoesNotModifySchema()
    {
        var schemaBefore = await ReadSchemaAsync();

        var (exitCode, output) = await RunCommandAsync("ceo.postgres@example.com", "Password123!");

        Assert.Equal(CeoBootstrapCommand.ExitSuccess, exitCode);
        Assert.Contains("Cuenta CEO creada", output);
        Assert.Contains("Base de datos destino", output);

        await using var context = CreateContext();
        var user = await context.Users.SingleAsync(u => u.Email == "ceo.postgres@example.com");
        Assert.Equal(UserRole.Ceo, user.Role);
        Assert.True(user.IsActive);

        var schemaAfter = await ReadSchemaAsync();
        Assert.Equal(schemaBefore, schemaAfter);
    }

    [RequiresPostgresFact]
    public async Task RunAsync_WhenCeoExists_ReturnsCeoAlreadyConfigured()
    {
        var (firstExitCode, _) = await RunCommandAsync("ceo.postgres.previo@example.com", "Password123!");
        Assert.Equal(CeoBootstrapCommand.ExitSuccess, firstExitCode);

        var (exitCode, output) = await RunCommandAsync("ceo.postgres.nuevo@example.com", "Password123!");

        Assert.Equal(CeoBootstrapCommand.ExitCeoAlreadyConfigured, exitCode);
        Assert.Contains("Ya existe una cuenta con rol Ceo", output);

        await using var context = CreateContext();
        Assert.False(await context.Users.AnyAsync(u => u.Email == "ceo.postgres.nuevo@example.com"));
        Assert.Equal(1, await context.Users.CountAsync(u => u.Role == UserRole.Ceo));
    }

    [RequiresPostgresFact]
    public async Task RunAsync_WhenCeoIsInactive_DoesNotCreateAnotherCeo()
    {
        var (firstExitCode, _) = await RunCommandAsync("ceo.postgres.inactivo@example.com", "Password123!");
        Assert.Equal(CeoBootstrapCommand.ExitSuccess, firstExitCode);

        await using (var context = CreateContext())
        {
            var ceo = await context.Users.SingleAsync(u => u.Email == "ceo.postgres.inactivo@example.com");
            ceo.IsActive = false;
            await context.SaveChangesAsync();
        }

        var (exitCode, output) = await RunCommandAsync("ceo.postgres.otro@example.com", "Password123!");

        Assert.Equal(CeoBootstrapCommand.ExitCeoAlreadyConfigured, exitCode);
        Assert.Contains("Ya existe una cuenta con rol Ceo", output);

        await using var contextAfter = CreateContext();
        Assert.False(await contextAfter.Users.AnyAsync(u => u.Email == "ceo.postgres.otro@example.com"));
        Assert.Equal(1, await contextAfter.Users.CountAsync(u => u.Role == UserRole.Ceo));
        Assert.False((await contextAfter.Users.SingleAsync(u => u.Role == UserRole.Ceo)).IsActive);
    }

    [RequiresPostgresFact]
    public async Task RunAsync_WhenEmailAlreadyExists_ReturnsEmailAlreadyExists()
    {
        await using (var context = CreateContext())
        {
            context.Users.Add(new User
            {
                Id = Guid.NewGuid(),
                FirstName = "Asesor",
                LastName = "Existente",
                Email = "asesor.postgres@example.com",
                IsActive = true,
                Role = UserRole.Advisor,
                PasswordHash = "hash",
            });
            await context.SaveChangesAsync();
        }

        var (exitCode, output) = await RunCommandAsync("asesor.postgres@example.com", "Password123!");

        Assert.Equal(CeoBootstrapCommand.ExitEmailAlreadyExists, exitCode);
        Assert.Contains("ya está registrado", output);

        await using var contextAfter = CreateContext();
        var user = await contextAfter.Users.SingleAsync(u => u.Email == "asesor.postgres@example.com");
        Assert.Equal(UserRole.Advisor, user.Role);
        Assert.Equal(0, await contextAfter.Users.CountAsync(u => u.Role == UserRole.Ceo));
    }

    private TraviDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<TraviDbContext>()
            .UseNpgsql(_databaseConnectionString)
            .Options;

        return new TraviDbContext(options);
    }

    private async Task<string> ReadSchemaAsync()
    {
        await using var connection = new NpgsqlConnection(_databaseConnectionString);
        await connection.OpenAsync();
        await using var command = connection.CreateCommand();
        command.CommandText =
            "SELECT table_name || '.' || column_name || ':' || data_type "
            + "FROM information_schema.columns "
            + "WHERE table_schema = 'public' "
            + "ORDER BY table_name, column_name";

        await using var reader = await command.ExecuteReaderAsync();
        var schema = new List<string>();
        while (await reader.ReadAsync())
        {
            schema.Add(reader.GetString(0));
        }

        return string.Join("|", schema);
    }

    private async Task<(int ExitCode, string Output)> RunCommandAsync(string email, string password)
    {
        var previousConnectionString = Environment.GetEnvironmentVariable("ConnectionStrings__TraviDb");
        var previousEmail = Environment.GetEnvironmentVariable("TRAVI_CEO_EMAIL");
        var previousPassword = Environment.GetEnvironmentVariable("TRAVI_CEO_PASSWORD");

        Environment.SetEnvironmentVariable("ConnectionStrings__TraviDb", _databaseConnectionString);
        Environment.SetEnvironmentVariable("TRAVI_CEO_EMAIL", email);
        Environment.SetEnvironmentVariable("TRAVI_CEO_PASSWORD", password);

        var originalOut = Console.Out;
        var originalError = Console.Error;
        var writer = new StringWriter();

        try
        {
            Console.SetOut(writer);
            Console.SetError(writer);

            var exitCode = await new CeoBootstrapCommand()
                .RunAsync(new[] { CeoBootstrapCommand.Trigger });

            return (exitCode, writer.ToString());
        }
        finally
        {
            Console.SetOut(originalOut);
            Console.SetError(originalError);
            Environment.SetEnvironmentVariable("ConnectionStrings__TraviDb", previousConnectionString);
            Environment.SetEnvironmentVariable("TRAVI_CEO_EMAIL", previousEmail);
            Environment.SetEnvironmentVariable("TRAVI_CEO_PASSWORD", previousPassword);
        }
    }
}
