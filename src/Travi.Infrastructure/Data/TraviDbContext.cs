using Microsoft.EntityFrameworkCore;
using Travi.Domain.Entities;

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

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<Property>()
            .HasIndex(p => p.Code)
            .IsUnique();
    }
}