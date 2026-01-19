[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$TemplateFile,

    [Parameter(Mandatory)]
    [string]$ParamFile,

    [Parameter()]
    [string]$Location = 'westeurope',

    [Parameter()]
    [ValidateSet('subscription', 'managementGroup')]
    [string]$Scope = 'subscription',

    [Parameter()]
    [string]$ManagementGroupId
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $TemplateFile)) { throw "Template not found: $TemplateFile" }
if (-not (Test-Path $ParamFile)) { throw "Param file not found: $ParamFile" }

switch ($Scope) {
    'subscription' {
        az deployment sub what-if `
            --location $Location `
            --template-file $TemplateFile `
            --parameters @$ParamFile
    }
    'managementGroup' {
        if (-not $ManagementGroupId) { throw 'ManagementGroupId is required when Scope=managementGroup' }
        az deployment mg what-if `
            --management-group-id $ManagementGroupId `
            --location $Location `
            --template-file $TemplateFile `
            --parameters @$ParamFile
    }
}
