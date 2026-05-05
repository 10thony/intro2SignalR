using System.Text;

namespace Intro2SignalR.Services.AutoEntity;

internal static class OracleToClrTypeMapper
{
    public static bool TryMap(OracleColumnModel col, out string clrType, out string? extraAttributeLine)
    {
        extraAttributeLine = null;
        var dt = col.DataType.ToUpperInvariant();

        switch (dt)
        {
            case "VARCHAR2":
            case "NVARCHAR2":
            case "CHAR":
            case "NCHAR":
            case "CLOB":
            case "NCLOB":
            case "LONG":
                clrType = col.IsNullable ? "string?" : "string";
                return true;
            case "JSON":
                clrType = col.IsNullable ? "string?" : "string";
                return true;
            case "RAW":
                if (col.DataLength == 16)
                {
                    clrType = col.IsNullable ? "Guid?" : "Guid";
                    return true;
                }

                clrType = col.IsNullable ? "byte[]?" : "byte[]";
                return true;
            case "NUMBER":
                clrType = MapNumber(col, out extraAttributeLine);
                return true;
            case "INTEGER":
            case "INT":
                clrType = col.IsNullable ? "int?" : "int";
                return true;
            case "BINARY_FLOAT":
                clrType = col.IsNullable ? "float?" : "float";
                return true;
            case "BINARY_DOUBLE":
            case "FLOAT":
                clrType = col.IsNullable ? "double?" : "double";
                return true;
            case "DATE":
                clrType = col.IsNullable ? "DateTime?" : "DateTime";
                return true;
            case "TIMESTAMP":
            case "TIMESTAMP(6)":
                clrType = col.IsNullable ? "DateTime?" : "DateTime";
                return true;
            case "TIMESTAMP WITH TIME ZONE":
            case "TIMESTAMP(6) WITH TIME ZONE":
                clrType = col.IsNullable ? "DateTimeOffset?" : "DateTimeOffset";
                return true;
            case "TIMESTAMP WITH LOCAL TIME ZONE":
                clrType = col.IsNullable ? "DateTime?" : "DateTime";
                return true;
            case "BLOB":
            case "BFILE":
                clrType = col.IsNullable ? "byte[]?" : "byte[]";
                return true;
            default:
                clrType = col.IsNullable ? "string?" : "string";
                return true;
        }
    }

    private static string MapNumber(OracleColumnModel col, out string? extraAttributeLine)
    {
        extraAttributeLine = null;
        var p = col.DataPrecision;
        var s = col.DataScale ?? 0;

        if (p == 1 && s == 0)
        {
            extraAttributeLine = null;
            return col.IsNullable ? "bool?" : "bool";
        }

        if (s == 0 && p is > 0 and <= 9)
            return col.IsNullable ? "int?" : "int";
        if (s == 0 && p is > 9 and <= 18)
            return col.IsNullable ? "long?" : "long";
        return col.IsNullable ? "decimal?" : "decimal";
    }

    public static bool IsBoolNumber(OracleColumnModel col) =>
        col.DataType.Equals("NUMBER", StringComparison.OrdinalIgnoreCase)
        && col.DataPrecision == 1
        && (col.DataScale ?? 0) == 0;

    public static string EscapeCsString(string? value)
    {
        if (value == null)
            return "\"\"";
        return "\"" + value.Replace("\\", "\\\\").Replace("\"", "\\\"").Replace("\r", "").Replace("\n", "\\n") + "\"";
    }

    public static string DescribeColumn(OracleColumnModel c)
    {
        var sb = new StringBuilder();
        sb.Append(c.ColumnName).Append(' ').Append(c.DataType);
        if (c.DataPrecision is not null)
        {
            sb.Append('(').Append(c.DataPrecision);
            if (c.DataScale is not null)
                sb.Append(',').Append(c.DataScale);
            sb.Append(')');
        }
        else if (c.DataLength is not null)
            sb.Append('(').Append(c.DataLength).Append(')');

        sb.Append(c.IsNullable ? " NULL" : " NOT NULL");
        if (c.IsIdentity)
            sb.Append(" IDENTITY");
        return sb.ToString();
    }
}
