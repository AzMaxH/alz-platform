targetScope = 'managementGroup'

@description('Management group id where governance artifacts are deployed.')
param managementGroupId string

@description('Deployment location for resources that require it (e.g., diagnostic settings).')
param location string = 'westeurope'

@description('Common tags.')
param tags object = {}

@description('Deploy the required tags initiative + assignment.')
param deployTaggingPolicies bool = true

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

@description('Policy enforcement mode. Use DoNotEnforce to test compliance without blocking deployments.')
@allowed([
	'Default'
	'DoNotEnforce'
])
param policyEnforcementMode string = 'Default'

@description('Deploy naming convention initiative + assignment (resource groups + optional resource types).')
param deployNamingPolicies bool = false

@description('Wildcard pattern enforced for Resource Group names. Example: rg-*-*-*-*-*')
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

var requiredTagsInitiativeName = 'alz-required-tags'
var namingInitiativeName = 'alz-naming-conventions'
var locationRestrictionsInitiativeName = 'alz-location-restrictions'

var requiredTagsInitiativeId = '${managementGroup().id}/providers/Microsoft.Authorization/policySetDefinitions/${requiredTagsInitiativeName}'
var namingInitiativeId = '${managementGroup().id}/providers/Microsoft.Authorization/policySetDefinitions/${namingInitiativeName}'
var locationRestrictionsInitiativeId = '${managementGroup().id}/providers/Microsoft.Authorization/policySetDefinitions/${locationRestrictionsInitiativeName}'

module requiredTags './initiatives/required-tags.bicep' = if (deployTaggingPolicies) {
	name: 'requiredTagsInitiative'
	params: {
		requiredTagNames: requiredTagNames
	}
}

resource requiredTagsAssignment 'Microsoft.Authorization/policyAssignments@2022-06-01' = if (deployTaggingPolicies) {
	name: requiredTagsInitiativeName
	dependsOn: [
		requiredTags
	]
	properties: {
		displayName: 'ALZ - Required tags'
		description: 'Assignment for required tags initiative.'
		policyDefinitionId: requiredTagsInitiativeId
		enforcementMode: policyEnforcementMode
	}
}

module naming './initiatives/naming-conventions.bicep' = if (deployNamingPolicies) {
	name: 'namingConventionsInitiative'
	params: {
		namingRules: namingRules
	}
}

resource namingAssignment 'Microsoft.Authorization/policyAssignments@2022-06-01' = if (deployNamingPolicies) {
	name: namingInitiativeName
	dependsOn: [
		naming
	]
	properties: {
		displayName: 'ALZ - Naming conventions'
		description: 'Assignment for naming conventions initiative.'
		policyDefinitionId: namingInitiativeId
		enforcementMode: policyEnforcementMode
		parameters: {
			resourceGroupNamePattern: {
				value: resourceGroupNamePattern
			}
		}
	}
}

module locations './initiatives/location-restrictions.bicep' = if (deployLocationRestrictions) {
	name: 'locationRestrictionsInitiative'
	params: {
		allowedLocations: allowedLocations
		allowedResourceGroupLocations: allowedResourceGroupLocations
	}
}

resource locationsAssignment 'Microsoft.Authorization/policyAssignments@2022-06-01' = if (deployLocationRestrictions) {
	name: locationRestrictionsInitiativeName
	dependsOn: [
		locations
	]
	properties: {
		displayName: 'ALZ - Location restrictions'
		description: 'Assignment for location restrictions initiative.'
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

output managementGroupIdEcho string = managementGroupId
output managementGroupScope string = managementGroup().id
output locationUsed string = location
output tagsEcho object = tags
output requiredTagsAssignmentId string = deployTaggingPolicies ? requiredTagsAssignment.id : ''
output namingAssignmentId string = deployNamingPolicies ? namingAssignment.id : ''
output locationRestrictionsAssignmentId string = deployLocationRestrictions ? locationsAssignment.id : ''
