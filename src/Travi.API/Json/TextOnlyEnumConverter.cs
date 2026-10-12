using System.Text.Json;
using System.Text.Json.Serialization;

namespace Travi.API.Json;

public class TextOnlyEnumConverter<T> : JsonConverter<T> where T : struct, Enum
{
    public override T Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
    {
        if (reader.TokenType != JsonTokenType.String)
        {
            throw new JsonException($"Se esperaba un valor textual para {typeof(T).Name}.");
        }

        var value = reader.GetString();

        if (value is null
            || !Enum.TryParse<T>(value, ignoreCase: true, out var result)
            || !Enum.IsDefined(result)
            || !string.Equals(Enum.GetName(result), value, StringComparison.OrdinalIgnoreCase))
        {
            throw new JsonException($"Valor inválido para {typeof(T).Name}: {value}.");
        }

        return result;
    }

    public override void Write(Utf8JsonWriter writer, T value, JsonSerializerOptions options)
    {
        writer.WriteStringValue(value.ToString());
    }
}
