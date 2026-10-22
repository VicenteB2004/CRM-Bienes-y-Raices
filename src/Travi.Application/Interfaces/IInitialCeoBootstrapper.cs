using Travi.Application.DTOs.Users;

namespace Travi.Application.Interfaces;

public interface IInitialCeoBootstrapper
{
    Task<InitialCeoResult> RunAsync(InitialCeoRequest request);
}
