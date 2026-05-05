namespace Intro2SignalR.Hubs;

public static class RoleGroups
{
    public const string Admin = "admin";
    public const string Viewer = "viewer";
    public const string Operator = "operator";

    public static readonly string[] All = [Admin, Viewer, Operator];
}
