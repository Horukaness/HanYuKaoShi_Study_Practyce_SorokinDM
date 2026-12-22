param(
    [Parameter(Mandatory)][ValidatePattern('^[a-z][a-z0-9_]{0,62}$')][string]$Database,
    [switch]$Seed
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$project = Join-Path $root 'src/HanYuKaoShi.Database'
$api = Join-Path $root '../server/HanYuKaoShi.Api'
function Assert-DatabaseStep {
    if ($LASTEXITCODE -ne 0) { throw "Ошибка установки БД, код $LASTEXITCODE" }
}
foreach ($key in 'PGHOST','PGPORT','PGUSER') {
    if (![Environment]::GetEnvironmentVariable($key)) { throw "Задайте $key" }
}
if ($Seed -and ($env:HANYU_SEED_ADMIN_PASSWORD.Length -lt 12 -or $env:HANYU_SEED_LEARNER_PASSWORD.Length -lt 12)) {
    throw 'Задайте пароли для начальных данных длиной от 12 символов.'
}
$exists = & psql -X -d postgres -At -v ON_ERROR_STOP=1 -c "SELECT 1 FROM pg_database WHERE datname='$Database'"
Assert-DatabaseStep
if ($exists) { throw 'База уже существует. Выберите другое имя.' }
foreach ($path in $project,$api) {
    & dotnet build $path -c Release
    Assert-DatabaseStep
}
& psql -X -d postgres -v ON_ERROR_STOP=1 -f "$root/sql/000_roles.sql"
Assert-DatabaseStep
& createdb --maintenance-db=postgres -O hanyu_owner $Database
Assert-DatabaseStep
$connection = [System.Data.Common.DbConnectionStringBuilder]::new()
$connection['Host'] = $env:PGHOST
$connection['Port'] = $env:PGPORT
$connection['Username'] = $env:PGUSER
$connection['Database'] = $Database
$oldDb = $env:HANYU_CONNECTION_STRING
$oldApi = $env:ConnectionStrings__Hanyu
$oldConfig = $env:HANYU_CONFIG
try {
    $env:HANYU_CONFIG = $null
    $env:ConnectionStrings__Hanyu = $env:HANYU_CONNECTION_STRING = $connection.ConnectionString
    $dll = "$project/bin/Release/net10.0/HanYuKaoShi.Database.dll"
    & dotnet $dll migrate
    Assert-DatabaseStep
    if ($Seed) {
        & dotnet $dll seed
        Assert-DatabaseStep
    }
    & dotnet "$api/bin/Release/net10.0/HanYuKaoShi.Api.dll" --migrate
    Assert-DatabaseStep
} finally {
    $env:HANYU_CONNECTION_STRING = $oldDb
    $env:ConnectionStrings__Hanyu = $oldApi
    $env:HANYU_CONFIG = $oldConfig
}
