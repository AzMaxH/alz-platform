using '../stacks/platform-governance-stack.bicep'

param managementGroupId = 'alz-platform'
param location = 'westeurope'

param tags = {
  owner: 'platform-team'
  repo: 'alz-platform'
}

// Toggle initiatives
param deployTaggingPolicies = true
param deployNamingPolicies = true
param deployLocationRestrictions = true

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

// Location restrictions
param allowedLocations = [
  'westeurope'
  'northeurope'
]

param allowedResourceGroupLocations = [
  'westeurope'
  'northeurope'
]

param policyEnforcementMode = 'Default'
