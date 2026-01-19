using '../stacks/hub-connectivity-stack.bicep'

param location = 'westeurope'
param hubResourceGroupName = 'rg-hub-prod'
param hubVnetName = 'vnet-hub-prod'
param hubAddressPrefixes = [
  '10.0.0.0/16'
]
param hubSubnets = [
  {
    name: 'AzureFirewallSubnet'
    addressPrefix: '10.0.0.0/26'
  }
  {
    name: 'snet-shared'
    addressPrefix: '10.0.1.0/24'
  }
]
param logAnalyticsWorkspaceName = 'law-hub-prod'
param tags = {
  environment: 'prod'
  platform: 'alz'
}
