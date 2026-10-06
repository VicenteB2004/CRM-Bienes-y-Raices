using System.ComponentModel.DataAnnotations;

namespace Travi.Application.DTOs.Properties;

public class PropertyQuery
{
    [Range(1, int.MaxValue)]
    public int Page { get; set; } = 1;

    [Range(1, 100)]
    public int PageSize { get; set; } = 10;

    public string? Search { get; set; }
}