targetScope = 'subscription'

@description('Management group id that contains the initiatives (policy set definitions) to assign. Typically your env MG: prod / nonprod / sandbox.')
param initiativeManagementGroupId string

@description('Optional suffix to keep assignment names unique (e.g., app1, finops, restricted).')
param assignmentNameSuffix string = ''

@description('Deploy required tags assignment at subscription scope.')
param deployTaggingPolicies bool = true

@description('Deploy naming convention assignment at subscription scope.')
param deployNamingPolicies bool = false

@description('Resource group naming wildcard pattern (for policy).')
param resourceGroupNamePattern string = 'rg-*-*-*-*-*'

@description('Deploy allowed locations assignment at subscription scope.')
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

var suffix = empty(assignmentNameSuffix) ? '' : '-${assignmentNameSuffix}'

var requiredTagsInitiativeName = 'alz-required-tags'
var namingInitiativeName = 'alz-naming-conventions'
var locationRestrictionsInitiativeName = 'alz-location-restrictions'

var mgScopeId = '/providers/Microsoft.Management/managementGroups/${initiativeManagementGroupId}'

var requiredTagsInitiativeId = '${mgScopeId}/providers/Microsoft.Authorization/policySetDefinitions/${requiredTagsInitiativeName}'
var namingInitiativeId = '${mgScopeId}/providers/Microsoft.Authorization/policySetDefinitions/${namingInitiativeName}'
var locationRestrictionsInitiativeId = '${mgScopeId}/providers/Microsoft.Authorization/policySetDefinitions/${locationRestrictionsInitiativeName}'

resource requiredTagsAssignment 'Microsoft.Authorization/policyAssignments@2022-06-01' = if (deployTaggingPolicies) {
  name: '${requiredTagsInitiativeName}${suffix}'
  properties: {
    displayName: 'ALZ - Required tags (subscription)'
    description: 'Assignment for required tags initiative at subscription scope.'
    policyDefinitionId: requiredTagsInitiativeId
    enforcementMode: policyEnforcementMode
  }
}

resource namingAssignment 'Microsoft.Authorization/policyAssignments@2022-06-01' = if (deployNamingPolicies) {
  name: '${namingInitiativeName}${suffix}'
  properties: {
    displayName: 'ALZ - Naming conventions (subscription)'
    description: 'Assignment for naming conventions initiative at subscription scope.'
    policyDefinitionId: namingInitiativeId
    enforcementMode: policyEnforcementMode
    parameters: {
      resourceGroupNamePattern: {
        value: resourceGroupNamePattern
      }
    }
  }
}

resource locationsAssignment 'Microsoft.Authorization/policyAssignments@2022-06-01' = if (deployLocationRestrictions) {
  name: '${locationRestrictionsInitiativeName}${suffix}'
  properties: {
    displayName: 'ALZ - Location restrictions (subscription)'
    description: 'Assignment for location restrictions initiative at subscription scope.'
    policyDefinitionId: locationRestrictionsInitiativeId
    enforcementMode: policyEnforcementMode
    parameters: {
      listOfAllowedLocations: {
        value: allowedLocations
      }
      listOfAllowedResourceGroupLocations: {
        value: length(allowedResourceGroupLocations) == 0 ? allowedLocations : allowedResourceGroupLocations
      }
    }
  }
}

output requiredTagsAssignmentId string = deployTaggingPolicies ? requiredTagsAssignment.id : ''
output namingAssignmentId string = deployNamingPolicies ? namingAssignment.id : ''
output locationRestrictionsAssignmentId string = deployLocationRestrictions ? locationsAssignment.id : ''
