Param(
  [Parameter(Mandatory = $true)]
  [ValidateSet('mg', 'sub')]
  [string]$Scope,

  [Parameter(Mandatory = $true)]
  [string]$Name,

  [string]$Repo = ''
)

$ErrorActionPreference = 'Stop'

$targetsFile = Join-Path $PSScriptRoot '..\deploy\targets.yaml'
if (-not (Test-Path $targetsFile)) {
  throw "targets.yaml not found at $targetsFile"
}

function Assert-Command([string]$CommandName) {
  if (-not (Get-Command $CommandName -ErrorAction SilentlyContinue)) {
    throw "Required command not found: $CommandName. Install it and retry."
  }
}

Assert-Command -CommandName 'gh'
Assert-Command -CommandName 'yq'

$repoArg = @()
if (-not [string]::IsNullOrWhiteSpace($Repo)) {
  $repoArg = @('--repo', $Repo)
}

if ($Scope -eq 'mg') {
  $workflow = (yq -r ".managementGroups[] | select(.name == \"$Name\") | .workflow" $targetsFile)
  if ([string]::IsNullOrWhiteSpace($workflow) -or $workflow -eq 'null') { throw "MG target not found: $Name" }

  $inputs = (yq -r ".managementGroups[] | select(.name == \"$Name\") | .inputs | to_entries | .[] | \"-f \(.key)=\(.value)\"" $targetsFile)
  if (-not $inputs) { throw "No inputs defined for MG target: $Name" }

  $args = @('workflow', 'run', "$workflow.yml") + $repoArg + ($inputs -split "`n" | Where-Object { $_ -ne '' })
  Write-Host ('Running: gh ' + ($args -join ' '))
  & gh @args
  exit 0
}

if ($Scope -eq 'sub') {
  $workflow = (yq -r ".subscriptions[] | select(.name == \"$Name\") | .workflow" $targetsFile)
  if ([string]::IsNullOrWhiteSpace($workflow) -or $workflow -eq 'null') { throw "Subscription target not found: $Name" }

  $inputs = (yq -r ".subscriptions[] | select(.name == \"$Name\") | .inputs | to_entries | .[] | \"-f \(.key)=\(.value)\"" $targetsFile)
  if (-not $inputs) { throw "No inputs defined for subscription target: $Name" }

  $args = @('workflow', 'run', "$workflow.yml") + $repoArg + ($inputs -split "`n" | Where-Object { $_ -ne '' })
  Write-Host ('Running: gh ' + ($args -join ' '))
  & gh @args
  exit 0
}

throw "Unsupported scope: $Scope"
