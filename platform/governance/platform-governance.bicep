targetScope = 'managementGroup'

@description('Management group id where governance artifacts are deployed.')
param managementGroupId string

@description('Deployment location for resources that require it (e.g., diagnostic settings).')
param location string = 'westeurope'

@description('Common tags.')
param tags object = {}

// Placeholder entrypoint for governance.
// Extend with: policy definitions/assignments, initiatives, role assignments, blueprint-like patterns.

output managementGroupIdEcho string = managementGroupId
output managementGroupScope string = managementGroup().id
output locationUsed string = location
output tagsEcho object = tags
