param(
  [string]$Container = "intro2signalr-oracle-21c",
  [string]$SystemPassword = $(if ($env:ORACLE_PASSWORD) { $env:ORACLE_PASSWORD } else { "Intro2SignalR_Oracle1" }),
  [string]$InvPassword = "InvSchema_Dev1",
  [string]$Service = "XEPDB1"
)

$ErrorActionPreference = "Stop"
$oracleDir = Join-Path $PSScriptRoot "oracle"
if (-not (Test-Path $oracleDir)) {
  throw "Expected folder not found: $oracleDir"
}

$systemConnect = "system/$SystemPassword@//localhost:1521/$Service"
$invConnect = "inv/$InvPassword@//localhost:1521/$Service"

function Invoke-OracleSql {
  param(
    [Parameter(Mandatory)][string]$Sql,
    [Parameter(Mandatory)][string]$Connect
  )
  $Sql | docker exec -i $Container sqlplus -S $Connect
  if ($LASTEXITCODE -ne 0) {
    throw "sqlplus failed (exit $LASTEXITCODE) for connect $Connect"
  }
}

Write-Host "Applying 00_create_inv_user.sql as SYSTEM..."
Invoke-OracleSql -Sql (Get-Content (Join-Path $oracleDir "00_create_inv_user.sql") -Raw -Encoding UTF8) -Connect $systemConnect

$files = @(
  "01_lookup_tables.sql",
  "02_inv_user.sql",
  "03_item.sql",
  "04_equipment.sql",
  "05_equipment_log.sql",
  "06_activity_log.sql",
  "07_indexes.sql",
  "08_triggers_updated_at.sql"
)

$header = @"
SET DEFINE OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE
WHENEVER OSERROR EXIT FAILURE
"@

$body = ($files | ForEach-Object { Get-Content (Join-Path $oracleDir $_) -Raw -Encoding UTF8 }) -join "`n`n"
$batch = "$header`n`n$body"

Write-Host "Applying schema objects as INV..."
Invoke-OracleSql -Sql $batch -Connect $invConnect

Write-Host "Running 09_smoke_verify.sql as INV..."
Invoke-OracleSql -Sql (Get-Content (Join-Path $oracleDir "09_smoke_verify.sql") -Raw -Encoding UTF8) -Connect $invConnect

Write-Host "Running 10_seed_reference_data.sql as INV..."
Invoke-OracleSql -Sql (Get-Content (Join-Path $oracleDir "10_seed_reference_data.sql") -Raw -Encoding UTF8) -Connect $invConnect

Write-Host "Running 11_seed_sample_inventory.sql as INV..."
Invoke-OracleSql -Sql (Get-Content (Join-Path $oracleDir "11_seed_sample_inventory.sql") -Raw -Encoding UTF8) -Connect $invConnect

Write-Host "Done."
