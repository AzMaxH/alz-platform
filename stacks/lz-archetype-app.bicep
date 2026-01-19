targetScope = 'subscription'

@description('Location for the landing zone.')
param location string

@description('Resource group name for the landing zone workload.')
param resourceGroupName string

@description('Common tags.')
param tags object = {}

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName
  location: location
  tags: tags
}

module archetype '../landingzones/archetypes/lz-archetype-app.bicep' = {
  scope: rg
  params: {
    tags: tags
  }
}

output resourceGroupId string = archetype.outputs.resourceGroupId
output storageAccountId string = archetype.outputs.storageAccountId
