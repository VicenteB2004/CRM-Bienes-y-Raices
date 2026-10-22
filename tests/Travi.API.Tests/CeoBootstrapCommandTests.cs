using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;
using Travi.API.Bootstrap;
using Travi.Domain.Entities;
using Travi.Domain.Enums;
using Travi.Infrastructure.Data;

namespace Travi.API.Tests;

/// <summary>
/// Pruebas del comando de configuración inicial ejecutando el comando real
/// contra una base de datos aislada en memoria. Cubren la detección de
/// argumentos, la validación de variables de entorno, los códigos de salida y
/// los mensajes, sin depender de un servidor PostgreSQL externo.
/// </summary>
[Collection("CLI")]
public class CeoBootstrapCommandTests
{
    private const string UnreachableConnectionString =
        "Host=127.0.0.1;Port=1;Database=pruebas;Username=pruebas;Password=claveSecreta;Timeout=2";

    private readonly InMemoryDatabaseRoot _databaseRoot = new();
    private readonly string _databaseName = $"CeoBootstrapCommand_{Guid.NewGuid():N}";

    [Fact]
    public void IsRequested_WithTrigger_ReturnsTrue()
    {
        Assert.True(CeoBootstrapCommand.IsRequested(new[] { CeoBootstrapCommand.Trigger }));
    }

    [Fact]
    public void IsRequested_WithTriggerInDifferentCase_ReturnsTrue()
    {
        Assert.True(CeoBootstrapCommand.IsRequested(new[] { "--BOOTSTRAP-CEO" }));
    }

    [Fact]
    public void IsRequested_WithoutTrigger_ReturnsFalse()
    {
        Assert.False(CeoBootstrapCommand.IsRequested(new[] { "--otro-argumento" }));
        Assert.False(CeoBootstrapCommand.IsRequested(Array.Empty<string>()));
    }

    [Fact]
    public async Task RunAsync_WithoutEnvironmentVariables_ReturnsInvalidInput()
    {
        var (exitCode, output) = await RunCommandAsync(
            email: null,
            password: null);

        Assert.Equal(CeoBootstrapCommand.ExitInvalidInput, exitCode);
        Assert.Contains("TRAVI_CEO_EMAIL", output);
        Assert.DoesNotContain("Cuenta CEO creada", output);
    }

    [Fact]
    public async Task RunAsync_WithoutPassword_ReturnsInvalidInput()
    {
        var (exitCode, output) = await RunCommandAsync(
            email: "ceo.sin.password@example.com",
            password: null);

        Assert.Equal(CeoBootstrapCommand.ExitInvalidInput, exitCode);
        Assert.Contains("TRAVI_CEO_PASSWORD", output);
    }

    [Fact]
    public async Task RunAsync_WithShortPassword_ReturnsInvalidInput()
    {
        var (exitCode, output) = await RunCommandAsync(
            email: "ceo.password.corto@example.com",
            password: "corta");

        Assert.Equal(CeoBootstrapCommand.ExitInvalidInput, exitCode);
        Assert.Contains("8 caracteres", output);
    }

    [Fact]
    public async Task RunAsync_CreatesCeoUserAndReturnsSuccess()
    {
        var (exitCode, output) = await RunCommandAsync(
            email: "ceo.comando@example.com",
            password: "Password123!");

        Assert.Equal(CeoBootstrapCommand.ExitSuccess, exitCode);
        Assert.Contains("Cuenta CEO creada", output);

        using var context = CreateContext();
        var user = await context.Users.SingleAsync(u => u.Email == "ceo.comando@example.com");

        Assert.Equal(UserRole.Ceo, user.Role);
        Assert.True(user.IsActive);
    }

    [Fact]
    public async Task RunAsync_WhenCeoAlreadyExists_ReturnsCeoAlreadyConfigured()
    {
        await RunCommandAsync(email: "ceo.previo.comando@example.com", password: "Password123!");

        var (exitCode, output) = await RunCommandAsync(
            email: "ceo.nuevo.comando@example.com",
            password: "Password123!");

        Assert.Equal(CeoBootstrapCommand.ExitCeoAlreadyConfigured, exitCode);
        Assert.Contains("Ya existe una cuenta con rol Ceo", output);

        using var context = CreateContext();
        Assert.False(await context.Users.AnyAsync(u => u.Email == "ceo.nuevo.comando@example.com"));
        Assert.Equal(1, await context.Users.CountAsync(u => u.Role == UserRole.Ceo));
    }

    [Fact]
    public async Task RunAsync_WhenCeoIsInactive_DoesNotCreateAnotherCeo()
    {
        await RunCommandAsync(email: "ceo.inactivo.comando@example.com", password: "Password123!");

        using (var context = CreateContext())
        {
            var ceo = await context.Users.SingleAsync(u => u.Email == "ceo.inactivo.comando@example.com");
            ceo.IsActive = false;
            await context.SaveChangesAsync();
        }

        var (exitCode, output) = await RunCommandAsync(
            email: "ceo.nuevo.inactivo.comando@example.com",
            password: "Password123!");

        Assert.Equal(CeoBootstrapCommand.ExitCeoAlreadyConfigured, exitCode);
        Assert.Contains("Ya existe una cuenta con rol Ceo", output);

        using var contextAfter = CreateContext();
        Assert.False(await contextAfter.Users.AnyAsync(u => u.Email == "ceo.nuevo.inactivo.comando@example.com"));
        Assert.Equal(1, await contextAfter.Users.CountAsync(u => u.Role == UserRole.Ceo));
        Assert.False((await contextAfter.Users.SingleAsync(u => u.Role == UserRole.Ceo)).IsActive);
    }

    [Fact]
    public async Task RunAsync_WhenEmailAlreadyExists_ReturnsEmailAlreadyExists()
    {
        using (var context = CreateContext())
        {
            context.Users.Add(new User
            {
                Id = Guid.NewGuid(),
                FirstName = "Asesor",
                LastName = "Existente",
                Email = "asesor.existente.comando@example.com",
                IsActive = true,
                Role = UserRole.Advisor,
                PasswordHash = "hash",
            });
            await context.SaveChangesAsync();
        }

        var (exitCode, output) = await RunCommandAsync(
            email: "asesor.existente.comando@example.com",
            password: "Password123!");

        Assert.Equal(CeoBootstrapCommand.ExitEmailAlreadyExists, exitCode);
        Assert.Contains("ya está registrado", output);

        using var contextAfter = CreateContext();
        var user = await contextAfter.Users.SingleAsync(u => u.Email == "asesor.existente.comando@example.com");
        Assert.Equal(UserRole.Advisor, user.Role);
        Assert.Equal(0, await contextAfter.Users.CountAsync(u => u.Role == UserRole.Ceo));
    }

    [Fact]
    public async Task RunAsync_DoesNotWritePasswordToOutput()
    {
        var (exitCode, output) = await RunCommandAsync(
            email: "ceo.sin.secretos@example.com",
            password: "ClaveSecreta123!");

        Assert.Equal(CeoBootstrapCommand.ExitSuccess, exitCode);
        Assert.DoesNotContain("ClaveSecreta123!", output);
    }

    [Fact]
    public async Task RunAsync_ShowsTargetDatabaseWithoutSecrets()
    {
        var (exitCode, output) = await RunCommandAsync(
            email: "ceo.destino@example.com",
            password: "Password123!");

        Assert.Equal(CeoBootstrapCommand.ExitSuccess, exitCode);
        Assert.Contains("Base de datos destino", output);
    }

    [Fact]
    public async Task RunAsync_WhenDatabaseIsUnreachable_ReturnsConnectionFailure()
    {
        var previous = Environment.GetEnvironmentVariable("ConnectionStrings__TraviDb");
        Environment.SetEnvironmentVariable("ConnectionStrings__TraviDb", UnreachableConnectionString);

        try
        {
            var (exitCode, output) = await RunCommandAsync(
                email: "ceo.sin.conexion@example.com",
                password: "Password123!",
                usePostgres: true);

            Assert.Equal(CeoBootstrapCommand.ExitConnectionFailure, exitCode);
            Assert.Contains("No se pudo conectar con la base de datos", output);
            Assert.DoesNotContain("claveSecreta", output);
            Assert.DoesNotContain("Unhandled exception", output);
            Assert.DoesNotContain("   at ", output);
        }
        finally
        {
            Environment.SetEnvironmentVariable("ConnectionStrings__TraviDb", previous);
        }
    }

    [Fact]
    public async Task RunAsync_WhenConnectionStringIsMissing_ReturnsDatabaseError()
    {
        var (exitCode, output) = await RunCommandAsync(
            email: "ceo.sin.cadena@example.com",
            password: "Password123!",
            database: new PostgresCeoBootstrapDatabase(null));

        Assert.Equal(CeoBootstrapCommand.ExitDatabaseError, exitCode);
        Assert.Contains("falta la cadena de conexión", output);
        Assert.Contains("ConnectionStrings:TraviDb", output);
        Assert.DoesNotContain("   at ", output);
        Assert.DoesNotContain("Unhandled exception", output);
        Assert.DoesNotContain("Host=", output);
        Assert.DoesNotContain("Password=", output);
    }

    [Fact]
    public async Task RunAsync_WhenConnectionStringIsEmpty_ReturnsDatabaseError()
    {
        var (exitCode, output) = await RunCommandAsync(
            email: "ceo.cadena.vacia@example.com",
            password: "Password123!",
            database: new PostgresCeoBootstrapDatabase(string.Empty));

        Assert.Equal(CeoBootstrapCommand.ExitDatabaseError, exitCode);
        Assert.Contains("falta la cadena de conexión", output);
        Assert.Contains("ConnectionStrings:TraviDb", output);
        Assert.DoesNotContain("   at ", output);
        Assert.DoesNotContain("Unhandled exception", output);
        Assert.DoesNotContain("Host=", output);
        Assert.DoesNotContain("Password=", output);
    }

    private TraviDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<TraviDbContext>()
            .UseInMemoryDatabase(_databaseName, _databaseRoot)
            .Options;

        return new TraviDbContext(options);
    }

    private async Task<(int ExitCode, string Output)> RunCommandAsync(
        string? email,
        string? password,
        bool usePostgres = false,
        ICeoBootstrapDatabase? database = null)
    {
        var previousEmail = Environment.GetEnvironmentVariable("TRAVI_CEO_EMAIL");
        var previousPassword = Environment.GetEnvironmentVariable("TRAVI_CEO_PASSWORD");

        Environment.SetEnvironmentVariable("TRAVI_CEO_EMAIL", email);
        Environment.SetEnvironmentVariable("TRAVI_CEO_PASSWORD", password);

        var originalOut = Console.Out;
        var originalError = Console.Error;
        var writer = new StringWriter();

        try
        {
            Console.SetOut(writer);
            Console.SetError(writer);

            var command = database is not null
                ? new CeoBootstrapCommand(_ => database)
                : usePostgres
                    ? new CeoBootstrapCommand()
                    : new CeoBootstrapCommand(_ => new InMemoryBootstrapDatabase(_databaseName, _databaseRoot));

            var exitCode = await command.RunAsync(new[] { CeoBootstrapCommand.Trigger });

            return (exitCode, writer.ToString());
        }
        finally
        {
            Console.SetOut(originalOut);
            Console.SetError(originalError);
            Environment.SetEnvironmentVariable("TRAVI_CEO_EMAIL", previousEmail);
            Environment.SetEnvironmentVariable("TRAVI_CEO_PASSWORD", previousPassword);
        }
    }

    private sealed class InMemoryBootstrapDatabase : ICeoBootstrapDatabase
    {
        private readonly string _databaseName;
        private readonly InMemoryDatabaseRoot _databaseRoot;

        public InMemoryBootstrapDatabase(string databaseName, InMemoryDatabaseRoot databaseRoot)
        {
            _databaseName = databaseName;
            _databaseRoot = databaseRoot;
        }

        public bool IsConnectionStringConfigured => true;

        public void Configure(DbContextOptionsBuilder optionsBuilder)
        {
            optionsBuilder.UseInMemoryDatabase(_databaseName, _databaseRoot);
        }

        public string? DescribeTarget()
        {
            return $"base de datos en memoria de pruebas ({_databaseName})";
        }
    }
}
