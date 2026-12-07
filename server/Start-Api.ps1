param([string]$ConfigFile=$env:HANYU_CONFIG,[string]$Dotnet='dotnet')
$ErrorActionPreference='Stop'
if([string]::IsNullOrWhiteSpace($ConfigFile) -or !(Test-Path -LiteralPath $ConfigFile)) {
    throw 'Укажите путь к конфигурации сервера через -ConfigFile или HANYU_CONFIG.'
}
$env:HANYU_CONFIG=(Resolve-Path -LiteralPath $ConfigFile).Path
$dotnetCommand=Get-Command $Dotnet -ErrorAction Stop
$env:DOTNET_ROOT=Split-Path $dotnetCommand.Source -Parent
$env:PATH="$env:DOTNET_ROOT;$env:PATH"
Push-Location "$PSScriptRoot/HanYuKaoShi.Api"
try {
    & $Dotnet run --project 'HanYuKaoShi.Api.csproj' --no-launch-profile
    if($LASTEXITCODE -ne 0){throw 'Сервер завершился с ошибкой.'}
} finally {
    Pop-Location
}
