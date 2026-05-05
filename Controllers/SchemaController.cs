using Intro2SignalR.Services.AutoEntity;
using Microsoft.AspNetCore.Mvc;

namespace Intro2SignalR.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class SchemaController(IAutoEntityService autoEntityService) : ControllerBase
{
    [HttpGet]
    public async Task<ActionResult<AutoEntitySchemaSnapshot>> GetSchema(CancellationToken cancellationToken)
    {
        var schema = await autoEntityService.GetSchemaAsync(cancellationToken);
        return Ok(schema);
    }
}
