targetScope = 'managementGroup'

@description('Management group id where governance is deployed.')
param managementGroupId string

@description('Deployment location (reserved).')
param location string = 'westeurope'

@description('Common tags.')
param tags object = {}

module governance '../platform/governance/platform-governance.bicep' = {
  scope: managementGroup(managementGroupId)
  params: {
    managementGroupId: managementGroupId
    location: location
    tags: tags
  }
}

output managementGroupScope string = governance.outputs.managementGroupScope
