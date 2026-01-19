targetScope = 'subscription'

@description('Deployment location.')
param location string

@description('Resource group name for hub resources.')
param hubResourceGroupName string

@description('Hub virtual network name.')
param hubVnetName string

@description('Hub virtual network address prefixes.')
param hubAddressPrefixes array

type SubnetConfig = {
  name: string
  addressPrefix: string
}

@description('Hub subnets to create.')
param hubSubnets SubnetConfig[]

@description('Optional Log Analytics workspace name. If empty, no workspace is created.')
param logAnalyticsWorkspaceName string = ''

@description('Common tags.')
param tags object = {}

resource hubRg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: hubResourceGroupName
  location: location
  tags: tags
}

module hubNetworking '../platform/networking/hub-networking.bicep' = {
  scope: hubRg
  params: {
    location: location
    vnetName: hubVnetName
    addressPrefixes: hubAddressPrefixes
    subnets: hubSubnets
    tags: tags
  }
}

module logAnalytics '../platform/observability/log-analytics.bicep' = if (logAnalyticsWorkspaceName != '') {
  scope: hubRg
  params: {
    location: location
    workspaceName: logAnalyticsWorkspaceName
    tags: tags
  }
}

output hubResourceGroupId string = hubRg.id
output hubVnetId string = hubNetworking.outputs.vnetId
output hubSubnetIds array = hubNetworking.outputs.subnetIds
output logAnalyticsWorkspaceId string = logAnalytics.?outputs.workspaceId ?? ''
