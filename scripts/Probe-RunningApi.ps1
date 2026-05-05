param(
    [string] $BaseUrl = 'http://localhost:5126',
    [int] $Iterations = 20,
    [int] $IntervalMs = 750,
    [int] $RequestTimeoutSec = 8,
    [int] $StartupWaitSec = 45,
    [switch] $ShowData,
    [int] $DataSampleSize = 5
)

$ErrorActionPreference = 'Stop'
$base = $BaseUrl.TrimEnd('/')

function Invoke-ProbeRequest {
    param(
        [Parameter(Mandatory = $true)] [string] $Uri,
        [Parameter(Mandatory = $true)] [string] $Name,
        [switch] $ExpectJsonArray
    )

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $resp = Invoke-WebRequest -Uri $Uri -UseBasicParsing -TimeoutSec $RequestTimeoutSec
        $sw.Stop()

        $count = $null
        if ($ExpectJsonArray) {
            $obj = $resp.Content | ConvertFrom-Json
            $count = (@($obj) | Measure-Object).Count
        }

        return [pscustomobject]@{
            Name      = $Name
            Ok        = $true
            Status    = [int]$resp.StatusCode
            Ms        = [math]::Round($sw.Elapsed.TotalMilliseconds, 2)
            Count     = $count
            Error     = $null
        }
    }
    catch {
        $sw.Stop()
        return [pscustomobject]@{
            Name      = $Name
            Ok        = $false
            Status    = $null
            Ms        = [math]::Round($sw.Elapsed.TotalMilliseconds, 2)
            Count     = $null
            Error     = $_.Exception.Message
        }
    }
}

Write-Host "Probing API at $base"
Write-Host "Iterations=$Iterations IntervalMs=$IntervalMs TimeoutSec=$RequestTimeoutSec StartupWaitSec=$StartupWaitSec"

# Wait for API to be reachable first to avoid immediate hard-fail noise.
$deadline = [DateTime]::UtcNow.AddSeconds($StartupWaitSec)
$ready = $false
while ([DateTime]::UtcNow -lt $deadline) {
    $readyResult = Invoke-ProbeRequest -Uri "$base/weatherforecast" -Name 'startup-weather'
    if ($readyResult.Ok -and $readyResult.Status -eq 200) {
        $ready = $true
        break
    }
    Start-Sleep -Milliseconds 400
}

if (-not $ready) {
    throw "API did not become reachable within $StartupWaitSec seconds at $base."
}

if ($ShowData) {
    Write-Host ''
    Write-Host 'Oracle-backed API data snapshot'
    try {
        $categories = Invoke-RestMethod -Uri "$base/api/Categories" -Method Get -TimeoutSec $RequestTimeoutSec
        $items = Invoke-RestMethod -Uri "$base/api/Items" -Method Get -TimeoutSec $RequestTimeoutSec
        $units = Invoke-RestMethod -Uri "$base/api/Units" -Method Get -TimeoutSec $RequestTimeoutSec

        Write-Host ("  Categories total: {0}" -f (@($categories).Count))
        Write-Host ("  Items total:      {0}" -f (@($items).Count))
        Write-Host ("  Units total:      {0}" -f (@($units).Count))
        Write-Host ''
        Write-Host ("  Sample Categories (first {0}):" -f $DataSampleSize)
        @($categories) | Select-Object -First $DataSampleSize | ConvertTo-Json -Depth 6
        Write-Host ("  Sample Items (first {0}):" -f $DataSampleSize)
        @($items) | Select-Object -First $DataSampleSize | ConvertTo-Json -Depth 6
        Write-Host ("  Sample Units (first {0}):" -f $DataSampleSize)
        @($units) | Select-Object -First $DataSampleSize | ConvertTo-Json -Depth 6
        Write-Host ''
    }
    catch {
        throw "Could not fetch data snapshot from API: $($_.Exception.Message)"
    }
}

$results = New-Object System.Collections.Generic.List[object]
for ($i = 1; $i -le $Iterations; $i++) {
    $weather = Invoke-ProbeRequest -Uri "$base/weatherforecast" -Name 'weather'
    $items = Invoke-ProbeRequest -Uri "$base/api/Items" -Name 'items' -ExpectJsonArray

    $results.Add([pscustomobject]@{
        Iteration = $i
        Weather   = $weather
        Items     = $items
    })

    $weatherMsg = if ($weather.Ok) { "OK status=$($weather.Status) ms=$($weather.Ms)" } else { "FAIL ms=$($weather.Ms) err=$($weather.Error)" }
    $itemsMsg = if ($items.Ok) { "OK status=$($items.Status) ms=$($items.Ms) count=$($items.Count)" } else { "FAIL ms=$($items.Ms) err=$($items.Error)" }
    Write-Host ("[{0}/{1}] weather: {2} | items: {3}" -f $i, $Iterations, $weatherMsg, $itemsMsg)

    if ($i -lt $Iterations) {
        Start-Sleep -Milliseconds $IntervalMs
    }
}

$weatherFailures = @($results | Where-Object { -not $_.Weather.Ok }).Count
$itemsFailures = @($results | Where-Object { -not $_.Items.Ok }).Count
$itemsCounts = @($results | ForEach-Object { $_.Items.Count } | Where-Object { $null -ne $_ })
$itemsMinCount = if ($itemsCounts.Count -gt 0) { ($itemsCounts | Measure-Object -Minimum).Minimum } else { $null }
$itemsMaxCount = if ($itemsCounts.Count -gt 0) { ($itemsCounts | Measure-Object -Maximum).Maximum } else { $null }

$weatherMs = @($results | ForEach-Object { $_.Weather.Ms })
$itemsMs = @($results | ForEach-Object { $_.Items.Ms })
$weatherAvg = [math]::Round((($weatherMs | Measure-Object -Average).Average), 2)
$itemsAvg = [math]::Round((($itemsMs | Measure-Object -Average).Average), 2)

Write-Host ''
Write-Host 'Probe summary'
Write-Host "  Weather failures: $weatherFailures / $Iterations"
Write-Host "  Items failures:   $itemsFailures / $Iterations"
Write-Host "  Weather avg ms:   $weatherAvg"
Write-Host "  Items avg ms:     $itemsAvg"
if ($null -ne $itemsMinCount) {
    Write-Host "  Items count range: $itemsMinCount .. $itemsMaxCount"
}

if ($weatherFailures -gt 0 -or $itemsFailures -gt 0) {
    exit 1
}

Write-Host 'All probe checks passed.'
