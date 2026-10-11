namespace Travi.Application.DTOs.Properties;

public class CreatePropertyResult
{
    public bool InvalidFeatures { get; set; }
    public PropertyResponse? Property { get; set; }
}
