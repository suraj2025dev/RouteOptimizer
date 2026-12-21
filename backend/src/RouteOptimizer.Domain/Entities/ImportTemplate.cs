namespace RouteOptimizer.Domain.Entities;

/// <summary>
/// A remembered column mapping for a recurring spreadsheet. <see cref="Signature"/> is the normalised header row, so
/// the same manifest layout is recognised next time and imported without asking again.
/// </summary>
public class ImportTemplate : SyncEntity
{
    public string Name { get; set; } = "";
    public string Signature { get; set; } = "";
    /// <summary>JSON object: stop field name → column index, e.g. { "line1": 2, "postcode": 5, "referenceNumber": 0 }.</summary>
    public string Mapping { get; set; } = "{}";
    public int HeaderRow { get; set; }
}
