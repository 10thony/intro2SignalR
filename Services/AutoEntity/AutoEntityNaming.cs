namespace Intro2SignalR.Services.AutoEntity;

internal static class AutoEntityNaming
{
    public static string TableToClassName(string oracleTableName)
    {
        var parts = oracleTableName.Split('_', StringSplitOptions.RemoveEmptyEntries);
        return string.Concat(parts.Select(ToTitleCasePart));
    }

    public static string ColumnToPropertyName(string oracleColumnName) => TableToClassName(oracleColumnName);

    private static string ToTitleCasePart(string s)
    {
        if (s.Length == 0)
            return s;
        if (s.Length == 1)
            return char.ToUpperInvariant(s[0]).ToString();
        return char.ToUpperInvariant(s[0]) + s[1..].ToLowerInvariant();
    }

    /// <summary>DbSet property name (e.g. Item -> Items, Category -> Categories).</summary>
    public static string ToDbSetName(string className)
    {
        if (className.Length <= 1)
            return className + "s";

        if (className.EndsWith("y", StringComparison.Ordinal))
        {
            var pen = className[^2];
            if (!"aeiouAEIOU".Contains(pen))
                return className[..^1] + "ies";
        }

        if (className.EndsWith("ch", StringComparison.OrdinalIgnoreCase)
            || className.EndsWith("sh", StringComparison.OrdinalIgnoreCase)
            || className.EndsWith("s", StringComparison.Ordinal)
            || className.EndsWith("x", StringComparison.Ordinal)
            || className.EndsWith("z", StringComparison.Ordinal))
            return className + "es";

        return className + "s";
    }

    /// <summary>API controller class name (e.g. Item -> ItemsController).</summary>
    public static string ToControllerClassName(string className) => ToDbSetName(className) + "Controller";
}
