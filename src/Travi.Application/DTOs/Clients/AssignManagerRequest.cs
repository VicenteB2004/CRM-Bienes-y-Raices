using System.ComponentModel.DataAnnotations;

namespace Travi.Application.DTOs.Clients;

public class AssignManagerRequest
{
    [Required]
    public Guid? ManagerUserId { get; set; }
}