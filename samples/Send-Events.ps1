# Sends the sample events to the printedPairEvents endpoint, one call per file.
#
# Local container (basic authentication):
#   .\Send-Events.ps1 -BaseUrl http://<container name>:7048/BC -Credential (Get-Credential)
# Online sandbox (bearer token of an Entra application that has the permission set "ZF Core API"):
#   .\Send-Events.ps1 -BaseUrl https://api.businesscentral.dynamics.com/v2.0/<tenant>/<environment> -Token $token
#
# No credentials are stored in this repository.
param(
    [Parameter(Mandatory)][string]$BaseUrl,
    [pscredential]$Credential,
    [string]$Token,
    [string]$CompanyName,
    [string]$Filter = '*.json'
)
$ErrorActionPreference = 'Stop'
$api = "$($BaseUrl.TrimEnd('/'))/api/zellerfeld/production/v1.0"
$common = @{ ContentType = 'application/json' }
if ($Token) { $common.Headers = @{ Authorization = "Bearer $Token" } }
elseif ($Credential) { $common.Credential = $Credential; if ($BaseUrl -like 'http://*') { $common.AllowUnencryptedAuthentication = $true } }
else { throw 'Pass -Credential or -Token.' }
if ($PSVersionTable.PSVersion.Major -lt 7) { $common.Remove('AllowUnencryptedAuthentication') }

$companies = (Invoke-RestMethod -Uri "$api/companies" @common).value
$company = if ($CompanyName) { $companies | Where-Object name -eq $CompanyName } else { $companies | Select-Object -First 1 }
if (-not $company) { throw "Company not found." }
Write-Host "Company: $($company.name)"

foreach ($file in Get-ChildItem $PSScriptRoot -Filter $Filter | Sort-Object Name) {
    try {
        $response = Invoke-RestMethod -Method Post -Uri "$api/companies($($company.id))/printedPairEvents" -Body (Get-Content $file.FullName -Raw) @common
        Write-Host ("{0,-38} stored   status={1} duplicateReceipts={2}" -f $file.Name, $response.status, $response.duplicateReceipts)
    }
    catch {
        $detail = $_.ErrorDetails.Message
        if ($detail) { try { $detail = ($detail | ConvertFrom-Json).error.message } catch { } } else { $detail = $_.Exception.Message }
        Write-Host ("{0,-38} refused  {1}" -f $file.Name, $detail)
    }
}
