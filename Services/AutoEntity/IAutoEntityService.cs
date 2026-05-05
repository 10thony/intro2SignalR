namespace Intro2SignalR.Services.AutoEntity;

public interface IAutoEntityService
{
    /// <summary>
    /// Reads the Oracle schema and creates entity, configuration, DbContext, and controller files
    /// when any expected model file is missing. If every user table already has a model file, does nothing.
    /// </summary>
    Task InitializeModelClassesAsync(CancellationToken cancellationToken = default);

    /// <summary>
    /// Ensures model files exist for all user tables, regenerates them from the live schema,
    /// and writes a migration note file when a model file changes (see naming: {ModelName}_MIGRATION_{n}.txt).
    /// </summary>
    Task RefreshModelClassesAsync(CancellationToken cancellationToken = default);

    /// <summary>
    /// Reads the live database schema used by AutoEntity generation and returns a
    /// JSON-serializable snapshot that clients can use to align their models.
    /// </summary>
    Task<AutoEntitySchemaSnapshot> GetSchemaAsync(CancellationToken cancellationToken = default);
}
