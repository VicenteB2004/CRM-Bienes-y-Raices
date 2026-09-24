namespace Travi.Application.DTOs.Clients;

public class AssignManagerResult
{
    public bool ClientNotFound { get; set; }
    public bool AdvisorNotFound { get; set; }
    public ClientResponse? Client { get; set; }
}