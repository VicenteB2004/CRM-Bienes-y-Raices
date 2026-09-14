using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Travi.Infrastructure.Data;

namespace Travi.API.Tests;

public class TraviApiFactory : WebApplicationFactory<Program>
{
    private readonly string _databaseName = $"TraviTestDb_{Guid.NewGuid():N}";

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseSetting("Jwt:SecretKey", "TraviTestSecretKey_0123456789_abcdefghijklmn");
        builder.UseSetting("Jwt:Issuer", "Travi");
        builder.UseSetting("Jwt:Audience", "TraviApp");

        builder.ConfigureServices(services =>
        {
            var descriptor = services.SingleOrDefault(
                d => d.ServiceType == typeof(DbContextOptions<TraviDbContext>));

            if (descriptor is not null)
            {
                services.Remove(descriptor);
            }

            services.AddDbContext<TraviDbContext>(options =>
                options.UseInMemoryDatabase(_databaseName));
        });
    }
}