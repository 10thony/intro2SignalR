namespace Intro2SignalR.Services.AutoEntity;

public sealed class OracleTableModel
{
    public required string TableName { get; init; }
    public required IReadOnlyList<OracleColumnModel> Columns { get; init; }
    public required IReadOnlyList<string> PrimaryKeyColumns { get; init; }
}

public sealed class OracleColumnModel
{
    public required string ColumnName { get; init; }
    public required string DataType { get; init; }
    public int? DataLength { get; init; }
    public int? DataPrecision { get; init; }
    public int? DataScale { get; init; }
    public bool IsNullable { get; init; }
    public bool IsIdentity { get; init; }
    public int ColumnId { get; init; }
}
