# Compiles the three apps, publishes them to a local Business Central container and runs the tests.
# Usage: .\scripts\Test-InContainer.ps1 -Container bc29 -Credential (Get-Credential) [-SymbolPath <folder with Microsoft symbols>]
# Without -SymbolPath the symbols are taken from .alpackages in the repository root.
param(
    [string]$Container = 'bc',
    [Parameter(Mandatory)][pscredential]$Credential,
    [string]$SymbolPath,
    [string]$Company,
    [switch]$SkipTests
)
$ErrorActionPreference = 'Stop'
$Root = Split-Path $PSScriptRoot -Parent
$Out = Join-Path $Root '.output'
if (-not $SymbolPath) { $SymbolPath = Join-Path $Root '.alpackages' }
New-Item -ItemType Directory -Force $Out | Out-Null
Import-Module BcContainerHelper -WarningAction SilentlyContinue 3>$null 6>$null | Out-Null

$alc = (Get-ChildItem "$env:USERPROFILE\.vscode\extensions\ms-dynamics-smb.al-*" | Sort-Object Name | Select-Object -Last 1).FullName + '\bin'
$apps = 'app', 'demo', 'test'

foreach ($folder in $apps) {
    $result = & "$alc\alc.exe" /project:"$Root\$folder" /packagecachepath:"$SymbolPath" /packagecachepath:"$Out" /out:"$Out\$folder.app" `
        /analyzer:"$alc\Microsoft.Dynamics.Nav.CodeCop.dll" /analyzer:"$alc\Microsoft.Dynamics.Nav.UICop.dll" /analyzer:"$alc\Microsoft.Dynamics.Nav.PerTenantExtensionCop.dll"
    $result | Where-Object { $_ -match ': (error|warning) ' } | ForEach-Object { Write-Host "  $_" }
    if ($LASTEXITCODE -ne 0) { throw "Compilation failed: $folder" }
    Write-Host "compiled $folder"
}

# Unpublish in reverse dependency order, then publish again. The data of the apps stays.
$installed = Get-BcContainerAppInfo -containerName $Container -tenantSpecificProperties 6>$null
foreach ($folder in 'test', 'demo', 'app') {
    $json = Get-Content "$Root\$folder\app.json" -Raw | ConvertFrom-Json
    $installed | Where-Object { $_.AppId -eq $json.id } | ForEach-Object {
        UnPublish-BcContainerApp -containerName $Container -appName $_.Name -publisher $_.Publisher -version $_.Version -unInstall 6>$null
    }
}
foreach ($folder in $apps) {
    Publish-BcContainerApp -containerName $Container -appFile "$Out\$folder.app" -skipVerification -sync -syncMode ForceSync -install 6>$null | Out-Null
    Write-Host "published $folder"
}
if ($SkipTests) { return }

$testApp = Get-Content "$Root\test\app.json" -Raw | ConvertFrom-Json
$params = @{
    containerName         = $Container
    credential            = $Credential
    extensionId           = $testApp.id
    detailed              = $true
    returnTrueIfAllPassed = $true
}
if ($Company) { $params.companyName = $Company }
$passed = Run-TestsInBcContainer @params
if (-not $passed) { throw 'Tests failed.' }
Write-Host 'All tests passed.'
