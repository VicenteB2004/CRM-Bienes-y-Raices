using System.Diagnostics;
using Travi.API.Bootstrap;

namespace Travi.API.Tests;

/// <summary>
/// Pruebas de la ejecución real del comando <c>--bootstrap-ceo</c> como
/// proceso independiente. Verifican el punto de entrada de la API, la
/// detección del argumento y el código de salida real del proceso, además del
/// contenido de la salida.
/// </summary>
[Collection("CLI")]
public class CeoBootstrapProcessTests
{
    private const string UnreachableConnectionString =
        "Host=127.0.0.1;Port=1;Database=pruebas;Username=pruebas;Password=claveSecretaProceso;Timeout=2";

    [Fact]
    public async Task Process_WithoutEnvironmentVariables_ReturnsInvalidInput()
    {
        var assemblyPath = ResolveApiAssemblyPath();
        var (exitCode, output) = await RunCommandProcessAsync(
            assemblyPath,
            new Dictionary<string, string?>
            {
                ["TRAVI_CEO_EMAIL"] = null,
                ["TRAVI_CEO_PASSWORD"] = null,
            });

        Assert.Equal(CeoBootstrapCommand.ExitInvalidInput, exitCode);
        Assert.Contains("TRAVI_CEO_EMAIL", output);
        Assert.DoesNotContain("Unhandled exception", output);
    }

    [Fact]
    public async Task Process_WhenDatabaseIsUnreachable_ReturnsConnectionFailure()
    {
        var assemblyPath = ResolveApiAssemblyPath();
        var (exitCode, output) = await RunCommandProcessAsync(
            assemblyPath,
            new Dictionary<string, string?>
            {
                ["TRAVI_CEO_EMAIL"] = "ceo.proceso@example.com",
                ["TRAVI_CEO_PASSWORD"] = "ClaveSecretaProceso123!",
                ["ConnectionStrings__TraviDb"] = UnreachableConnectionString,
            });

        Assert.Equal(CeoBootstrapCommand.ExitConnectionFailure, exitCode);
        Assert.Contains("No se pudo conectar con la base de datos", output);
        Assert.Contains("Base de datos destino", output);
        Assert.DoesNotContain("ClaveSecretaProceso123!", output);
        Assert.DoesNotContain("claveSecretaProceso", output);
        Assert.DoesNotContain("Unhandled exception", output);
        Assert.DoesNotContain("   at ", output);
    }

    private static async Task<(int ExitCode, string Output)> RunCommandProcessAsync(
        string assemblyPath,
        IDictionary<string, string?> environment)
    {
        var startInfo = new ProcessStartInfo("dotnet")
        {
            WorkingDirectory = Path.GetDirectoryName(assemblyPath)!,
            RedirectStandardOutput = true,
            RedirectStandardError = true,
            UseShellExecute = false,
        };

        startInfo.ArgumentList.Add(assemblyPath);
        startInfo.ArgumentList.Add(CeoBootstrapCommand.Trigger);

        foreach (var variable in environment)
        {
            startInfo.Environment[variable.Key] = variable.Value;
        }

        using var process = Process.Start(startInfo)!;

        var standardOutput = process.StandardOutput.ReadToEndAsync();
        var standardError = process.StandardError.ReadToEndAsync();

        if (!process.WaitForExit(120_000))
        {
            process.Kill(entireProcessTree: true);
            throw new TimeoutException("El comando --bootstrap-ceo no terminó en el tiempo esperado.");
        }

        await Task.WhenAll(standardOutput, standardError);

        return (process.ExitCode, await standardOutput + await standardError);
    }

    /// <summary>
    /// Localiza el ensamblado de la API ya compilado. Las pruebas se ejecutan
    /// dentro del proyecto de pruebas, por lo que el ensamblado se busca en las
    /// carpetas de compilación del proyecto de la API.
    /// </summary>
    private static string ResolveApiAssemblyPath()
    {
        var directory = new DirectoryInfo(AppContext.BaseDirectory);

        while (directory is not null)
        {
            var binDirectory = Path.Combine(directory.FullName, "src", "Travi.API", "bin");

            if (Directory.Exists(binDirectory))
            {
                var assembly = Directory
                    .EnumerateFiles(binDirectory, "Travi.API.dll", SearchOption.AllDirectories)
                    .Where(path => path.Contains("net8.0", StringComparison.OrdinalIgnoreCase))
                    .OrderBy(path => path, StringComparer.Ordinal)
                    .FirstOrDefault();

                if (assembly is not null)
                {
                    return assembly;
                }
            }

            directory = directory.Parent;
        }

        throw new FileNotFoundException(
            "No se encontró el ensamblado Travi.API.dll. Compile la solución antes de ejecutar las pruebas.");
    }
}
