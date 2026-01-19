using '../stacks/platform-governance-stack.bicep'

// Example: governance applied at the SANDBOX management group
param managementGroupId = 'alz-sandbox'
param location = 'westeurope'

param tags = {
  owner: 'platform-team'
  repo: 'alz-platform'
}

// Toggle initiatives
param deployTaggingPolicies = true
param deployNamingPolicies = false
param deployLocationRestrictions = true

// SANDBOX: be permissive on regions but still avoid accidental global sprawl
param allowedLocations = [
  'westeurope'
  'northeurope'
  'uksouth'
]

// Required tags enforcement (minimal set is common in sandbox)
param requiredTagNames = [
  'env'
  'project'
  'owner'
]

param policyEnforcementMode = 'DoNotEnforce'
