namespace Intro2SignalR.Hubs;

public interface INotificationsClient
{
    Task ReceiveMessage(string message);
    Task ItemChanged(string action, string itemId);
}
