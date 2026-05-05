using System.Data;
using System.Globalization;
using Oracle.ManagedDataAccess.Client;

namespace Intro2SignalR.Services.AutoEntity;

public sealed class OracleSchemaReader(string connectionString)
{
    public async Task<IReadOnlyList<OracleTableModel>> ReadUserTablesAsync(CancellationToken cancellationToken)
    {
        await using var conn = new OracleConnection(connectionString);
        await conn.OpenAsync(cancellationToken);

        var tableNames = await ReadTableNamesAsync(conn, cancellationToken);
        var pkMap = await ReadPrimaryKeysAsync(conn, cancellationToken);
        var tables = new List<OracleTableModel>();

        foreach (var table in tableNames)
        {
            var cols = await ReadColumnsAsync(conn, table, cancellationToken);
            pkMap.TryGetValue(table, out var pkCols);
            pkCols ??= [];
            tables.Add(
                new OracleTableModel
                {
                    TableName = table,
                    Columns = cols,
                    PrimaryKeyColumns = pkCols,
                });
        }

        return tables;
    }

    private static async Task<List<string>> ReadTableNamesAsync(OracleConnection conn, CancellationToken ct)
    {
        const string sql =
            """
            SELECT t.table_name
            FROM user_tables t
            WHERE (t.secondary IS NULL OR t.secondary IN ('N', 'NO'))
              AND (t.nested IS NULL OR t.nested IN ('N', 'NO'))
              AND t.table_name NOT LIKE 'BIN$%'
              AND t.table_name NOT LIKE 'DR$%'
              AND t.table_name NOT LIKE 'MDRT%'
              AND t.table_name NOT LIKE 'MLOG$%'
            ORDER BY t.table_name
            """;

        await using var cmd = new OracleCommand(sql, conn);
        await using var reader = await cmd.ExecuteReaderAsync(ct);
        var list = new List<string>();
        while (await reader.ReadAsync(ct))
            list.Add(reader.GetString(0));
        return list;
    }

    private static async Task<Dictionary<string, List<string>>> ReadPrimaryKeysAsync(
        OracleConnection conn,
        CancellationToken ct)
    {
        const string sql =
            """
            SELECT cc.table_name, cc.column_name, cc.position
            FROM user_constraints c
            JOIN user_cons_columns cc
              ON c.constraint_name = cc.constraint_name
             AND c.owner = cc.owner
            WHERE c.constraint_type = 'P'
              AND c.owner = USER
            ORDER BY cc.table_name, cc.position
            """;

        await using var cmd = new OracleCommand(sql, conn);
        await using var reader = await cmd.ExecuteReaderAsync(ct);
        var map = new Dictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);
        while (await reader.ReadAsync(ct))
        {
            var table = reader.GetString(0);
            var col = reader.GetString(1);
            if (!map.TryGetValue(table, out var list))
            {
                list = [];
                map[table] = list;
            }

            list.Add(col);
        }

        return map;
    }

    private static async Task<IReadOnlyList<OracleColumnModel>> ReadColumnsAsync(
        OracleConnection conn,
        string tableName,
        CancellationToken ct)
    {
        const string sql =
            """
            SELECT column_name,
                   data_type,
                   data_length,
                   data_precision,
                   data_scale,
                   nullable,
                   column_id,
                   identity_column
            FROM user_tab_columns
            WHERE table_name = :t
            ORDER BY column_id
            """;

        await using var cmd = new OracleCommand(sql, conn);
        cmd.Parameters.Add("t", OracleDbType.Varchar2).Value = tableName;
        await using var reader = await cmd.ExecuteReaderAsync(ct);
        var list = new List<OracleColumnModel>();
        while (await reader.ReadAsync(ct))
        {
            // column_name, data_type, data_length, data_precision, data_scale, nullable, column_id, identity_column
            var nullable = string.Equals(reader.GetString(5), "Y", StringComparison.OrdinalIgnoreCase);
            var identity =
                !reader.IsDBNull(7)
                && string.Equals(reader.GetString(7), "YES", StringComparison.OrdinalIgnoreCase);

            list.Add(
                new OracleColumnModel
                {
                    ColumnName = reader.GetString(0),
                    DataType = reader.GetString(1),
                    DataLength = reader.IsDBNull(2) ? null : Convert.ToInt32(reader.GetDecimal(2)),
                    DataPrecision = reader.IsDBNull(3) ? null : Convert.ToInt32(reader.GetDecimal(3)),
                    DataScale = reader.IsDBNull(4) ? null : Convert.ToInt32(reader.GetDecimal(4)),
                    IsNullable = nullable,
                    IsIdentity = identity,
                    ColumnId = Convert.ToInt32(reader.GetDecimal(6), CultureInfo.InvariantCulture),
                });
        }

        return list;
    }
}
