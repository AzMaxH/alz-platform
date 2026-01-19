// SAP landing zone wrapper (placeholder)

targetScope = 'subscription'

param location string
param resourceGroupName string
param tags object = {}

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName
  location: location
  tags: tags
}

module archetype '../archetypes/lz-archetype-app.bicep' = {
  scope: rg
  params: {
    tags: tags
  }
}

output resourceGroupId string = archetype.outputs.resourceGroupId
