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
}