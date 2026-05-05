using Microsoft.AspNetCore.SignalR;
using Microsoft.EntityFrameworkCore;
using Intro2SignalR.Data;

namespace Intro2SignalR.Hubs;

public class NotificationsHub : Hub<INotificationsClient>
{
    private readonly AppDbContext _db;

    public NotificationsHub(AppDbContext db)
    {
        _db = db;
    }

    public Task Broadcast(string message) =>
        Clients.All.ReceiveMessage(message);

    public async Task JoinRoleGroup(string roleName, CancellationToken ct = default)
    {
        var normalized = roleName.Trim().ToLowerInvariant();
        var exists = await _db.Roles.AsNoTracking().AnyAsync(r => r.Name == normalized, ct);
        if (!exists)
        {
            throw new HubException($"Unknown role '{roleName}'.");
        }

        await Groups.AddToGroupAsync(Context.ConnectionId, normalized, ct);
    }

    public async Task LeaveRoleGroup(string roleName, CancellationToken ct = default)
    {
        var normalized = roleName.Trim().ToLowerInvariant();
        await Groups.RemoveFromGroupAsync(Context.ConnectionId, normalized, ct);
    }


}
