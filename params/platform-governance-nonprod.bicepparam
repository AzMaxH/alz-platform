using '../stacks/platform-governance-stack.bicep'

// Example: governance applied at the NONPROD management group
param managementGroupId = 'alz-nonprod'
param location = 'westeurope'

param tags = {
  owner: 'platform-team'
  repo: 'alz-platform'
}

// Toggle initiatives
param deployTaggingPolicies = true
param deployNamingPolicies = true
param deployLocationRestrictions = true

// NONPROD often allows more regions than PROD
param allowedLocations = [
  'westeurope'
  'northeurope'
  'swedencentral'
]

param allowedResourceGroupLocations = [
  'westeurope'
  'northeurope'
  'swedencentral'
]

// Required tags enforcement
param requiredTagNames = [
  'env'
  'region'
  'project'
  'workload'
  'owner'
  'opsteam'
  'costcenter'
  'department'
  'businessunit'
  'repo'
]

// Naming conventions
param resourceGroupNamePattern = 'rg-*-*-*-*-*'

param namingRules = [
  {
    resourceType: 'Microsoft.Storage/storageAccounts'
    namePattern: 'st*-*-*-*-*'
  }
]

// Tip: start with DoNotEnforce to measure compliance in nonprod
param policyEnforcementMode = 'DoNotEnforce'
