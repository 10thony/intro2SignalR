param(
    [string] $BaseUrl = 'http://localhost:5126'
)

$ErrorActionPreference = 'Stop'
$base = $BaseUrl.TrimEnd('/')

$irmParams = @{}
if ($base.StartsWith('https:', [StringComparison]::OrdinalIgnoreCase)) {
    if ($PSVersionTable.PSVersion.Major -ge 6) {
        $irmParams['SkipCertificateCheck'] = $true
    }
}

Write-Host "Using base URL: $base"
Write-Host 'GET /api/Categories'
try {
    $cats = Invoke-RestMethod -Uri "$base/api/Categories" -Method Get @irmParams
}
catch {
    Write-Error "Could not reach $base - is Kestrel running? Try: -BaseUrl 'http://localhost:YOUR_PORT'"
    throw
}
if (-not @($cats).Count) { throw 'no categories' }
$cat = @($cats)[0]
$cid = [decimal]$cat.categoryId
Write-Host "  categoryId=$cid"

Write-Host 'GET /api/Categories/{id}'
$c1 = Invoke-RestMethod -Uri "$base/api/Categories/$cid" -Method Get @irmParams
$orig = [string]$c1.name
$new = "$orig|apitest-$([Guid]::NewGuid().ToString('N').Substring(0, 8))"

Write-Host 'PUT /api/Categories/{id} (update)'
$jb = @{ categoryId = $cid; name = $new } | ConvertTo-Json -Compress
Invoke-RestMethod -Uri "$base/api/Categories/$cid" -Method Put -Body $jb -ContentType 'application/json; charset=utf-8' @irmParams
$c2 = Invoke-RestMethod -Uri "$base/api/Categories/$cid" -Method Get @irmParams
if ([string]$c2.name -ne $new) { throw "PUT category failed: got '$($c2.name)'" }

Write-Host 'PUT /api/Categories/{id} (restore)'
$jr = @{ categoryId = $cid; name = $orig } | ConvertTo-Json -Compress
Invoke-RestMethod -Uri "$base/api/Categories/$cid" -Method Put -Body $jr -ContentType 'application/json; charset=utf-8' @irmParams

Write-Host 'GET /api/Items'
$items = Invoke-RestMethod -Uri "$base/api/Items" -Method Get @irmParams
if (-not @($items).Count) { throw 'no items' }
$it = @($items)[0]
$iid = [Guid]::Parse([string]$it.itemId)
Write-Host "  itemId=$iid SKU=$($it.sku)"

Write-Host 'GET /api/Items/{id}'
$it2 = Invoke-RestMethod -Uri "$base/api/Items/$iid" -Method Get @irmParams

Write-Host 'PUT /api/Items/{id} (description)'
$desc = 'live-test ' + (Get-Date -Format 'o')
$ib = [ordered]@{
    itemId       = $it2.itemId
    sku          = $it2.sku
    name         = $it2.name
    description  = $desc
    categoryId   = $it2.categoryId
    unitId       = $it2.unitId
    reorderQty   = $it2.reorderQty
    createdAt    = $it2.createdAt
    updatedAt    = $it2.updatedAt
} | ConvertTo-Json -Depth 5 -Compress
Invoke-RestMethod -Uri "$base/api/Items/$iid" -Method Put -Body $ib -ContentType 'application/json; charset=utf-8' @irmParams
$it3 = Invoke-RestMethod -Uri "$base/api/Items/$iid" -Method Get @irmParams
if ([string]$it3.description -ne $desc) { throw "PUT item failed: got '$($it3.description)'" }

Write-Host 'GET smoke: Units, Roles, ActivityLogs'
$null = Invoke-RestMethod -Uri "$base/api/Units" -Method Get @irmParams
$null = Invoke-RestMethod -Uri "$base/api/Roles" -Method Get @irmParams
$null = Invoke-RestMethod -Uri "$base/api/ActivityLogs" -Method Get @irmParams

Write-Host 'All checks passed.'
