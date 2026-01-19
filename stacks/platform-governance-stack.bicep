targetScope = 'managementGroup'

@description('Management group id where governance is deployed.')
param managementGroupId string

@description('Deployment location (reserved).')
param location string = 'westeurope'

@description('Common tags.')
param tags object = {}

@description('List of required tag names enforced via Azure Policy on resources and resource groups.')
param requiredTagNames array = [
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

@description('Deploy required tags initiative + assignment.')
param deployTaggingPolicies bool = true

@description('Deploy naming convention initiative + assignment.')
param deployNamingPolicies bool = false

@description('Resource group naming wildcard pattern (for policy).')
param resourceGroupNamePattern string = 'rg-*-*-*-*-*'

type NamingRule = {
  resourceType: string
  namePattern: string
}

@description('Optional naming rules for specific resource types.')
param namingRules NamingRule[] = []

@description('Deploy allowed locations initiative + assignment.')
param deployLocationRestrictions bool = false

@description('Allowed Azure locations for resources. Example: [\'westeurope\', \'northeurope\']')
param allowedLocations array = []

@description('Allowed Azure locations for resource groups. If empty, defaults to allowedLocations.')
param allowedResourceGroupLocations array = []

@description('Policy enforcement mode. Use DoNotEnforce to test compliance without blocking deployments.')
@allowed([
  'Default'
  'DoNotEnforce'
])
param policyEnforcementMode string = 'Default'

module governance '../platform/governance/platform-governance.bicep' = {
  scope: managementGroup(managementGroupId)
  params: {
    managementGroupId: managementGroupId
    location: location
    tags: tags
    deployTaggingPolicies: deployTaggingPolicies
    requiredTagNames: requiredTagNames
    policyEnforcementMode: policyEnforcementMode
    deployNamingPolicies: deployNamingPolicies
    resourceGroupNamePattern: resourceGroupNamePattern
    namingRules: namingRules
    deployLocationRestrictions: deployLocationRestrictions
    allowedLocations: allowedLocations
    allowedResourceGroupLocations: allowedResourceGroupLocations
  }
}

output managementGroupScope string = governance.outputs.managementGroupScope
output namingAssignmentId string = governance.outputs.namingAssignmentId
output locationRestrictionsAssignmentId string = governance.outputs.locationRestrictionsAssignmentId
