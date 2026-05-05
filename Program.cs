using Intro2SignalR.Data;
using Intro2SignalR.Hubs;
using Intro2SignalR.Services.AutoEntity;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddOpenApi();
builder.Services.AddSignalR();

builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
    {
        policy.AllowAnyHeader().AllowAnyMethod().AllowAnyOrigin();
    });
});

builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseOracle(
        builder.Configuration.GetConnectionString("DefaultConnection"),
        oracleOptions => oracleOptions.CommandTimeout(30)));

builder.Services.AddScoped<IAutoEntityService, AutoEntityService>();

var app = builder.Build();

if (args.Contains("--verify-auto-entity", StringComparer.OrdinalIgnoreCase))
{
    using var scope = app.Services.CreateScope();
    var autoEntity = scope.ServiceProvider.GetRequiredService<IAutoEntityService>();
    await autoEntity.InitializeModelClassesAsync();
    await autoEntity.RefreshModelClassesAsync();

    using (var dbScope = app.Services.CreateScope())
    {
        var db = dbScope.ServiceProvider.GetRequiredService<AppDbContext>();
        if (!await db.Database.CanConnectAsync())
            throw new InvalidOperationException("EF Core could not open a connection after model generation.");
        _ = await db.Items.AsNoTracking().LongCountAsync();
    }

    Console.WriteLine("Auto-entity: InitializeModelClasses and RefreshModelClasses completed;" +
        " EF connectivity and Items query OK.");
    return;
}

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

app.UseHttpsRedirection();
app.UseCors();
app.UseAuthorization();

app.MapControllers();
app.MapHub<NotificationsHub>("/hubs/notifications", options =>
{
    options.AllowStatefulReconnects = true;
});

app.Run();
