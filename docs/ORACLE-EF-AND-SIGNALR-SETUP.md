

# Web API setup: Oracle + EF Core, then SignalR

This guide is split into two phases: wire the API to Oracle with Entity Framework Core, then add real-time messaging with SignalR. It is written for an ASP.NET Core Web API (this repo targets **.NET 10**).

**Why this is not the same as "Oracle ODBC" in docs**

- The Oracle page you linked ([Installing and configuring Oracle Data Provider for .NET](https://docs.oracle.com/en/database/oracle/oracle-database/26/odpnt/install.html)) is about **ODP.NET** (Oracle Data Provider for .NET): managed or core drivers used by .NET apps.
- **Entity Framework Core** with Oracle uses that stack under the hood (via NuGet), not the generic **ODBC** driver layer.
- **ODBC** (`Driver={Oracle in ...}`) is still valid for tools, legacy apps, or raw `OdbcConnection` code—but the official **Oracle EF Core** provider expects an **ODP.NET-style** connection string, not an ODBC DSN string.

If you only care about EF Core + Web API, follow Phase 1 as written (ODP.NET via packages). If you specifically need ODBC, see [Optional: ODBC-only connections](#optional-odbc-only-connections) at the end.

---

## Phase 1 — Oracle + Entity Framework Core

### 1. Run Oracle (local)

This repo's Compose file starts Oracle XE on port **1521** with a password from `ORACLE_PASSWORD` (default in compose: `Intro2SignalR_Oracle1`).

From the `infra` folder:

```powershell
docker compose up -d
```

Wait until the database accepts connections (first boot can take several minutes).

**[NEW] Tip:** If using the popular `gvenzl/oracle-xe` image instead of Oracle's official image, note that newer "Free" tags use the PDB service name **`FREEPDB1`** rather than `XEPDB1`. The XE 18c/21c tags still use `XEPDB1`. Check your image's documentation and adjust `Data Source` accordingly.

Apply your schema user script if you have not already (creates user `inv`, etc.):

- `infra/db/oracle/00_create_inv_user.sql` — run as `SYSTEM` (or `SYS`) against PDB **`XEPDB1`**.

### 2. Add NuGet packages

In your API project directory:

```powershell
dotnet add package Oracle.EntityFrameworkCore
dotnet add package Microsoft.EntityFrameworkCore.Design --version <match-your-ef-major>
```

**Version rule:** pick `Oracle.EntityFrameworkCore` and `Microsoft.EntityFrameworkCore.*` versions that share the same **EF Core major** (e.g. EF Core 10.x with the Oracle package line that lists EF Core 10 support on NuGet). If you upgrade the SDK / templates later, re-check compatibility on [nuget.org/packages/Oracle.EntityFrameworkCore](https://www.nuget.org/packages/Oracle.EntityFrameworkCore).

**[UPDATED]** For .NET 10 projects, use **`Oracle.EntityFrameworkCore` version 10.23.26000 or later** (released November 2025). This version targets `net10.0` and depends on `Microsoft.EntityFrameworkCore.Relational >= 10.0.0 && < 11.0.0` and `Oracle.ManagedDataAccess.Core >= 23.26.0 && < 24.0.0`.

`Microsoft.EntityFrameworkCore.Design` is mainly for **migrations** from the CLI (`dotnet ef`); it is often referenced with `PrivateAssets="all"` so it is not published with the app.

### 3. Connection string

Add a connection string for **Easy Connect** (or TNS) pointing at your PDB **service name** — for XE images that is usually `XEPDB1`.

Example for `appsettings.Development.json` (adjust user/password/host to match your environment):

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "User Id=inv;Password=InvSchema_Dev1;Data Source=localhost:1521/XEPDB1"
  }
}
```

**Pieces:**

| Part | Meaning |
|------|--------|
| `User Id` / `Password` | Oracle schema user |
| `Data Source=host:port/service` | Easy Connect: host, listener port, **service name** (PDB) |

For TLS, wallets, or RAC, use Oracle's connection string documentation for ODP.NET Core (same doc family as the install page above).

### 4. DbContext

Create a `DbContext` and one or more `DbSet<>` properties for your entities. Example skeleton:

```csharp
using Microsoft.EntityFrameworkCore;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

    // public DbSet<YourEntity> YourEntities => Set<YourEntity>();
}
```

### 5. Register EF Core in `Program.cs`

```csharp
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseOracle(builder.Configuration.GetConnectionString("DefaultConnection")));
```

**[NEW] Optional — SQL compatibility level:** If your Oracle database is 23ai or later, you can opt into newer type mappings (e.g., native `BOOLEAN` columns instead of `NUMBER(1)` for .NET `bool`):

```csharp
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseOracle(
        builder.Configuration.GetConnectionString("DefaultConnection"),
        o => o.UseOracleSQLCompatibility(OracleSQLCompatibility.DatabaseVersion23)));
```

If running against Oracle XE 21c, the default (`DatabaseVersion21`) is appropriate and no extra configuration is needed.

**[NEW] Important:** Oracle's documentation explicitly warns: **Do not use Oracle built-in accounts (SYS, SYSTEM) to store Entity Framework Migrations.** Always use a dedicated application schema user (like `inv` in this guide).

### 6. Migrations (optional but typical)

Install the EF CLI tool (once per machine):

```powershell
dotnet tool install --global dotnet-ef
```

Create a migration and update the database:

```powershell
dotnet ef migrations add InitialCreate --project Intro2SignalR.csproj
dotnet ef database update --project Intro2SignalR.csproj
```

**Note:** the Oracle user needs `CREATE TABLE` (and related) privileges—your `00_create_inv_user.sql` already grants typical app privileges.

**[NEW] Known limitation (EF Core 9 Oracle provider; verify if fixed in 10):** The Oracle EF Core 9 provider does not support **database lock during migrations** (concurrent migration protection). If multiple instances of your app could start simultaneously and run migrations, consider using an external coordination mechanism or running migrations from a single deployment step.

### 7. Smoke-test from an API

Inject `AppDbContext` into a controller (or minimal API) and run a simple query or `Database.CanConnect()` once to verify connectivity.

### Phase 1 checklist

- [ ] Oracle container healthy, PDB reachable
- [ ] App user exists and password matches connection string
- [ ] `Oracle.EntityFrameworkCore` + matching `Microsoft.EntityFrameworkCore` packages
- [ ] `AddDbContext` + `UseOracle` registered
- [ ] Migrations applied (if you use migrations)

---

## Phase 2 — SignalR on the same Web API

SignalR adds a persistent channel (WebSockets when possible, with fallback transports) so the server can push updates to clients. Overview: [ASP.NET Core SignalR — Introduction](https://learn.microsoft.com/en-us/aspnet/core/signalr/introduction?view=aspnetcore-10.0).

### 1. Add SignalR services

In `Program.cs`:

```csharp
builder.Services.AddSignalR();
```

If a **browser** on another origin will call your API and hub, configure **CORS** to allow credentials and map the client origin before `MapHub`.

### 2. Add a hub

Create a class that inherits `Hub` (or `Hub<T>` for a strongly typed client interface):

```csharp
using Microsoft.AspNetCore.SignalR;

public class NotificationsHub : Hub
{
    public Task Broadcast(string message) =>
        Clients.All.SendAsync("ReceiveMessage", message);
}
```

Client method name **`ReceiveMessage`** must match what the JavaScript / .NET client registers.

**[NEW] Best practice — Strongly typed hubs:** For compile-time safety (especially on larger projects), prefer `Hub<T>`:

```csharp
public interface INotificationsClient
{
    Task ReceiveMessage(string message);
}

public class NotificationsHub : Hub<INotificationsClient>
{
    public Task Broadcast(string message) =>
        Clients.All.ReceiveMessage(message);
}
```

This prevents typos in method name strings and enables refactoring support. Note: using `Hub<T>` disables the generic `SendAsync` method.

**[NEW] Important hub lifecycle notes** (from Microsoft docs):
- **Do not store state** in hub class properties. Each hub method call executes on a new hub instance.
- **Do not instantiate a hub** directly via DI. To push messages from elsewhere, use `IHubContext<THub>`.
- Always **`await`** async hub methods—calling `Clients.All.SendAsync(...)` without `await` can fail if the hub method completes before the send finishes.

### 3. Map the hub URL

Still in `Program.cs`, after `app` is built and middleware is in a sensible order:

```csharp
app.MapHub<NotificationsHub>("/hubs/notifications");
```

Your WebSocket endpoint becomes something like: `wss://localhost:<port>/hubs/notifications` (exact URL depends on hosting and TLS).

### 4. Call clients from elsewhere in the app

Inject `IHubContext<NotificationsHub>` where you need to push (services, background workers, controllers):

```csharp
await hubContext.Clients.All.SendAsync("ReceiveMessage", "Hello from the server");
```

**[NEW]** If using a strongly typed hub, inject `IHubContext<NotificationsHub, INotificationsClient>` instead:

```csharp
await hubContext.Clients.All.ReceiveMessage("Hello from the server");
```

### 5. Minimal client notes

- **Browser:** use `@microsoft/signalr` (npm) or the CDN approach from Microsoft's tutorials; build `HubConnection` pointing at `/hubs/notifications`.
- **.NET client:** `HubConnectionBuilder` with the same base URL + hub path.

**[NEW] Stateful reconnect** (available .NET 8+): SignalR supports automatic stateful reconnect where the server buffers messages during brief disconnects. This is relevant for unreliable networks. Enable on the server via `MapHub` options:

```csharp
app.MapHub<NotificationsHub>("/hubs/notifications", options =>
{
    options.AllowStatefulReconnects = true;
});
```

The client must also opt in. This is optional but worth knowing about for production scenarios.

### Phase 2 checklist

- [ ] `AddSignalR()` registered
- [ ] Hub class created and `MapHub<THub>(path)` configured
- [ ] CORS correct if cross-origin browser clients
- [ ] Client subscribes to server-invoked method names (`ReceiveMessage`, etc.)

---

## Optional: ODBC-only connections

Use ODBC when something external requires a DSN or the ODBC driver stack (reporting tools, older integration). Typical connection pattern:

```csharp
using System.Data.Odbc;

var csb = new OdbcConnectionStringBuilder
{
    Driver = "{Oracle in instantclient_...}", // exact name from ODBC Data Source Administrator
    // or use Dsn = "YourDsn",
};
// set UID, PWD, DBQ / server parts per your ODBC driver docs
```

**EF Core:** there is no first-party **Oracle.EntityFrameworkCore** provider that sits on top of ODBC. For EF + Oracle, stay with **ODP.NET** (Phase 1). For ODBC, plan on **Dapper**, raw ADO.NET, or a third-party EF provider that explicitly supports ODBC—each has trade-offs.

---

## **[NEW]** Oracle EF Core 10 Feature Highlights

Since this project targets .NET 10, here are notable capabilities available in `Oracle.EntityFrameworkCore` 10.x:

- **AI Vector data types** — `VectorDistance`, `VectorEmbedding`, `ToVector` EF functions for working with Oracle Database vectors (requires Oracle 26ai and `OracleSQLCompatibility.DatabaseVersion23` or higher).
- **Auto-compiled models with MSBuild integration** — large models compile automatically, eliminating manual `UseModel` calls.
- **`UseSeeding` / `UseAsyncSeeding`** — declarative data seeding during `EnsureCreated`.
- **SQL pruning** — unnecessary tables and projection columns are removed from generated SQL.
- **Inlined uncorrelated subqueries** — referenced `IQueryable` instances execute in a single round trip rather than multiple.
- **`COUNT != 0` → `EXISTS` optimization** — more efficient SQL for presence checks.
- **Spatial data types via NetTopologySuite** — supported.
- **Not supported:** Database lock during migrations (concurrent migration protection), read-only primitive collections (check if resolved in EF Core 10 release notes).

---

## Reference links

- [Oracle — Installing and configuring Oracle Data Provider for .NET](https://docs.oracle.com/en/database/oracle/oracle-database/26/odpnt/install.html) (background on managed vs core drivers and configuration)
- **[NEW]** [Oracle — ODP.NET Entity Framework Core documentation](https://docs.oracle.com/en/database/oracle/oracle-database/26/odpnt/ODPEFCore.html) (features, API, scaffolding, requirements)
- **[NEW]** [Oracle — EF Core System Requirements](https://docs.oracle.com/en/database/oracle/oracle-database/26/odpnt/InstallEFCoreRequirements.html) (version compatibility matrix)
- **[NEW]** [NuGet — Oracle.EntityFrameworkCore](https://www.nuget.org/packages/Oracle.EntityFrameworkCore) (latest versions and dependency info)
- [Microsoft Learn — SignalR introduction (ASP.NET Core 10)](https://learn.microsoft.com/en-us/aspnet/core/signalr/introduction?view=aspnetcore-10.0)
- **[NEW]** [Microsoft Learn — SignalR configuration (ASP.NET Core 10)](https://learn.microsoft.com/en-us/aspnet/core/signalr/configuration?view=aspnetcore-10.0)
- **[NEW]** [Microsoft Learn — Use hubs in SignalR](https://learn.microsoft.com/en-us/aspnet/core/signalr/hubs?view=aspnetcore-9.0) (hub lifecycle, strongly typed hubs, DI)
- **[NEW]** [Microsoft Learn — SignalR in background services](https://learn.microsoft.com/en-us/aspnet/core/signalr/background-services?view=aspnetcore-9.0)

---

## Quick mental model

```text
Phase 1: HTTP API + DbContext → ODP.NET (NuGet) → Oracle listener → PDB (e.g. XEPDB1)
Phase 2: Same host app + Hub + IHubContext → WebSockets/SSE/Long polling → clients
```

You keep **controllers/minimal APIs** for request/response and add **hubs** for server-push; both can share the same DI container and EF `DbContext` patterns.

---
