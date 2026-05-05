<#.SYNOPSIS
  Starts Intro2SignalR on a loopback port and exercises the same API flows as Intro2SignalR.AutoApi.http
  (GET collections, GET by id, PUT round-trip for Category and Item).
#>
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$projectDir = $repoRoot
$csproj = Join-Path $projectDir 'Intro2SignalR.csproj'
if (-not (Test-Path $csproj)) {
    Write-Error "Intro2SignalR.csproj not found at $csproj"
}

$port = Get-Random -Minimum 38000 -Maximum 65000
$baseUrl = "http://127.0.0.1:$port"
Write-Host "Starting API at $baseUrl ..."

$psi = [System.Diagnostics.ProcessStartInfo]@{
    FileName        = 'dotnet'
    Arguments       = "run --project `"$csproj`" --no-launch-profile --urls $baseUrl"
    WorkingDirectory = $projectDir
    UseShellExecute = $false
    CreateNoWindow  = $true
}
$proc = [System.Diagnostics.Process]::Start($psi)

function Wait-ApiReady {
    param([string]$Url, [int]$TimeoutSec = 90)
    $deadline = [DateTime]::UtcNow.AddSeconds($TimeoutSec)
    while ([DateTime]::UtcNow -lt $deadline) {
        try {
            Invoke-WebRequest -Uri "$Url/api/Categories" -UseBasicParsing -TimeoutSec 3 | Out-Null
            return
        }
        catch {
            Start-Sleep -Milliseconds 400
        }
    }
    throw "API did not become ready within ${TimeoutSec}s."
}

try {
    Wait-ApiReady -Url $baseUrl

    Write-Host '--- GET /api/Categories ---'
    $cats = Invoke-RestMethod -Uri "$baseUrl/api/Categories" -Method Get
    if (-not $cats -or $cats.Count -lt 1) { throw 'Expected at least one category from seed data.' }
    Write-Host ("Categories count: {0}" -f @($cats).Count)

    $cat = @($cats)[0]
    $cid = [decimal]$cat.categoryId
    Write-Host '--- GET /api/Categories/{id} ---'
    $catOne = Invoke-RestMethod -Uri "$baseUrl/api/Categories/$cid" -Method Get
    if ([string]$catOne.name -ne [string]$cat.name) { throw 'GET by id returned unexpected name.' }

    $originalName = [string]$cat.name
    $suffix = [Guid]::NewGuid().ToString('N').Substring(0, 8)
    $newName = "$originalName|ps-verify-$suffix"
    Write-Host '--- PUT /api/Categories/{id} (update) ---'
    $catBody = @{ categoryId = $cid; name = $newName } | ConvertTo-Json -Compress
    Invoke-RestMethod -Uri "$baseUrl/api/Categories/$cid" -Method Put -Body $catBody -ContentType 'application/json; charset=utf-8'

    $catAfter = Invoke-RestMethod -Uri "$baseUrl/api/Categories/$cid" -Method Get
    if ([string]$catAfter.name -ne $newName) { throw "Category name did not persist after PUT (got '$($catAfter.name)')." }

    Write-Host '--- PUT /api/Categories/{id} (restore) ---'
    $restoreBody = @{ categoryId = $cid; name = $originalName } | ConvertTo-Json -Compress
    Invoke-RestMethod -Uri "$baseUrl/api/Categories/$cid" -Method Put -Body $restoreBody -ContentType 'application/json; charset=utf-8'

    Write-Host '--- GET /api/Items ---'
    $items = Invoke-RestMethod -Uri "$baseUrl/api/Items" -Method Get
    if (-not $items -or @($items).Count -lt 1) { throw 'Expected at least one item from seed data.' }
    $item = @($items)[0]
    $itemId = [Guid]::Parse([string]$item.itemId)
    Write-Host ("First item SKU: {0}" -f $item.sku)

    Write-Host '--- GET /api/Items/{id} ---'
    $itemOne = Invoke-RestMethod -Uri "$baseUrl/api/Items/$itemId" -Method Get
    if ([string]$itemOne.sku -ne [string]$item.sku) { throw 'GET item by id mismatch.' }

    $newDesc = "PS verify $(Get-Date -Format 'o')"
    Write-Host '--- PUT /api/Items/{id} (update description) ---'
    $itemBody = [ordered]@{
        itemId       = $item.itemId
        sku          = $item.sku
        name         = $item.name
        description  = $newDesc
        categoryId   = $item.categoryId
        unitId       = $item.unitId
        reorderQty   = $item.reorderQty
        createdAt    = $item.createdAt
        updatedAt    = $item.updatedAt
    } | ConvertTo-Json -Depth 5 -Compress
    Invoke-RestMethod -Uri "$baseUrl/api/Items/$itemId" -Method Put -Body $itemBody -ContentType 'application/json; charset=utf-8'

    $itemAfter = Invoke-RestMethod -Uri "$baseUrl/api/Items/$itemId" -Method Get
    if ([string]$itemAfter.description -ne $newDesc) { throw "Item description did not persist after PUT (got '$($itemAfter.description)')." }

    Write-Host '--- GET smoke: Units, Roles, ActivityLogs ---'
    $null = Invoke-RestMethod -Uri "$baseUrl/api/Units" -Method Get
    $null = Invoke-RestMethod -Uri "$baseUrl/api/Roles" -Method Get
    $null = Invoke-RestMethod -Uri "$baseUrl/api/ActivityLogs" -Method Get

    Write-Host 'All API checks passed.'
}
finally {
    if ($null -ne $proc -and -not $proc.HasExited) {
        Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
    }
    if ($null -ne $proc) { $proc.Dispose() }
}
