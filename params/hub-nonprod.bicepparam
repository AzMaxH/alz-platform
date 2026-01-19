using '../stacks/hub-connectivity-stack.bicep'

param location = 'westeurope'
param hubResourceGroupName = 'rg-hub-nonprod'
param hubVnetName = 'vnet-hub-nonprod'
param hubAddressPrefixes = [
  '10.10.0.0/16'
]
param hubSubnets = [
  {
    name: 'AzureFirewallSubnet'
    addressPrefix: '10.10.0.0/26'
  }
  {
    name: 'snet-shared'
    addressPrefix: '10.10.1.0/24'
  }
]
param logAnalyticsWorkspaceName = 'law-hub-nonprod'
param tags = {
  environment: 'nonprod'
  platform: 'alz'
}
