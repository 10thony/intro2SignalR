namespace Intro2SignalR.Services.AutoEntity;

public sealed class AutoEntitySchemaSnapshot
{
    public required DateTime RetrievedAtUtc { get; init; }
    public required IReadOnlyList<AutoEntityTableSchema> Tables { get; init; }
}

public sealed class AutoEntityTableSchema
{
    public required string TableName { get; init; }
    public required string EntityClassName { get; init; }
    public required string DbSetName { get; init; }
    public required string ControllerName { get; init; }
    public required string SchemaFingerprint { get; init; }
    public required IReadOnlyList<string> PrimaryKeyColumns { get; init; }
    public required IReadOnlyList<AutoEntityColumnSchema> Columns { get; init; }
}

public sealed class AutoEntityColumnSchema
{
    public required string ColumnName { get; init; }
    public required string PropertyName { get; init; }
    public required string ClrType { get; init; }
    public required string DataType { get; init; }
    public int? DataLength { get; init; }
    public int? DataPrecision { get; init; }
    public int? DataScale { get; init; }
    public required bool IsNullable { get; init; }
    public required bool IsIdentity { get; init; }
    public required int ColumnId { get; init; }
}
