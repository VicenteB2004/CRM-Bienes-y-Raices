using Microsoft.EntityFrameworkCore;
using Travi.Domain.Entities;
using Travi.Domain.Enums;

namespace Travi.Infrastructure.Data;

public class TraviDbContext : DbContext
{
    public TraviDbContext(DbContextOptions<TraviDbContext> options)
        : base(options)
    {
        
    }
    public DbSet<User> Users => Set<User>();
    public DbSet<Client> Clients => Set<Client>();
    public DbSet<Property> Properties => Set<Property>();
    public DbSet<Feature> Features => Set<Feature>();
    public DbSet<PropertyFeature> PropertyFeatures => Set<PropertyFeature>();
    public DbSet<PropertyBusinessType> PropertyBusinessTypes => Set<PropertyBusinessType>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<Property>()
            .HasIndex(p => p.Code)
            .IsUnique();
        modelBuilder.Entity<PropertyFeature>()
            .HasKey(pf => new { pf.PropertyId, pf.FeatureId });

        modelBuilder.Entity<PropertyFeature>()
            .HasOne(pf => pf.Property)
            .WithMany(p => p.PropertyFeatures)
            .HasForeignKey(pf => pf.PropertyId);

        modelBuilder.Entity<PropertyFeature>()
            .HasOne(pf => pf.Feature)
            .WithMany(f => f.PropertyFeatures)
            .HasForeignKey(pf => pf.FeatureId);

        modelBuilder.Entity<PropertyBusinessType>()
            .HasKey(pbt => new { pbt.PropertyId, pbt.BusinessType });

        modelBuilder.Entity<PropertyBusinessType>()
            .HasOne(pbt => pbt.Property)
            .WithMany(p => p.PropertyBusinessTypes)
            .HasForeignKey(pbt => pbt.PropertyId);

        var featureData = new[]
        {
            new Feature { Id = Guid.Parse("a6d7e8f9-0c1d-2e3f-4a5b-6c7d8e9f0a1b"), Name = "Aire acondicionado", Category = FeatureCategory.Interna },
            new Feature { Id = Guid.Parse("b7e8f90a-1d2e-3f4a-5b6c-7d8e9f0a1b2c"), Name = "Amoblado", Category = FeatureCategory.Interna },
            new Feature { Id = Guid.Parse("c8f90a1b-2e3f-4a5b-6c7d-8e9f0a1b2c3d"), Name = "Balcón", Category = FeatureCategory.Interna },
            new Feature { Id = Guid.Parse("d9a01b2c-3f4a-5b6c-7d8e-9f0a1b2c3d4e"), Name = "Internet", Category = FeatureCategory.Interna },
            new Feature { Id = Guid.Parse("ea1b2c3d-4a5b-6c7d-8e9f-0a1b2c3d4e5f"), Name = "Jacuzzi", Category = FeatureCategory.Interna },
            new Feature { Id = Guid.Parse("fb2c3d4e-5b6c-7d8e-9f0a-1b2c3d4e5f60"), Name = "Cocina equipada", Category = FeatureCategory.Interna },
            new Feature { Id = Guid.Parse("0c3d4e5f-6c7d-8e9f-0a1b-2c3d4e5f6071"), Name = "Terraza", Category = FeatureCategory.Interna },
            new Feature { Id = Guid.Parse("1d4e5f60-7d8e-9f0a-1b2c-3d4e5f607182"), Name = "Área social", Category = FeatureCategory.Externa },
            new Feature { Id = Guid.Parse("2e5f6071-8e9f-0a1b-2c3d-4e5f60718293"), Name = "Jardín", Category = FeatureCategory.Externa },
            new Feature { Id = Guid.Parse("3f607182-9f0a-1b2c-3d4e-5f60718293a4"), Name = "Patio", Category = FeatureCategory.Externa },
            new Feature { Id = Guid.Parse("40607183-a01b-2c3d-4e5f-60718293a4b5"), Name = "Cancha deportiva", Category = FeatureCategory.Externa },
            new Feature { Id = Guid.Parse("51618294-b12c-3d4e-5f60-718293a4b5c6"), Name = "Gimnasio", Category = FeatureCategory.Externa },
            new Feature { Id = Guid.Parse("627293a5-c23d-4e5f-6071-8293a4b5c6d7"), Name = "Piscina", Category = FeatureCategory.Externa },
            new Feature { Id = Guid.Parse("7382a4b6-d34e-5f60-7182-93a4b5c6d7e8"), Name = "Ascensor", Category = FeatureCategory.Externa },
            new Feature { Id = Guid.Parse("8493a4b7-e45f-6071-8293-a4b5c6d7e8f9"), Name = "Seguridad", Category = FeatureCategory.Externa }
        };
        modelBuilder.Entity<Feature>().HasData(featureData);

    }
}