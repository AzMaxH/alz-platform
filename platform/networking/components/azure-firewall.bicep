targetScope = 'resourceGroup'

@description('Location for Azure Firewall resources.')
param location string

@description('Azure Firewall name.')
param firewallName string

@description('Firewall policy name (optional). If empty, policy is not created.')
param firewallPolicyName string = ''

@description('Name of the hub virtual network (in the same resource group scope as this module).')
param hubVnetName string

@description('Name of the firewall subnet (must be AzureFirewallSubnet).')
param firewallSubnetName string = 'AzureFirewallSubnet'

@description('Public IP name for Firewall.')
param publicIpName string = '${firewallName}-pip'

@description('Firewall SKU name.')
@allowed([
  'AZFW_VNet'
  'AZFW_Hub'
])
param skuName string = 'AZFW_VNet'

@description('Firewall SKU tier.')
@allowed([
  'Standard'
  'Premium'
])
param skuTier string = 'Standard'

@description('Tags applied to resources.')
param tags object = {}

resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  name: hubVnetName
}

resource firewallSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-11-01' existing = {
  name: firewallSubnetName
  parent: vnet
}

module publicIp 'br/public:avm/res/network/public-ip-address:0.12.0' = {
  name: 'pip-${uniqueString(resourceGroup().id, publicIpName)}'
  params: {
    name: publicIpName
    location: location
    publicIPAllocationMethod: 'Static'
    skuName: 'Standard'
    availabilityZones: []
    tags: tags
  }
}

module firewallPolicy 'br/public:avm/res/network/firewall-policy:0.3.4' = if (firewallPolicyName != '') {
  name: 'fwpol-${uniqueString(resourceGroup().id, firewallPolicyName)}'
  params: {
    name: firewallPolicyName
    location: location
    tier: skuTier
    tags: tags
  }
}

var firewallPolicyResourceId = firewallPolicy.?outputs.resourceId ?? ''

resource firewall 'Microsoft.Network/azureFirewalls@2023-11-01' = {
  name: firewallName
  location: location
  tags: tags
  properties: {
    sku: {
      name: skuName
      tier: skuTier
    }
    firewallPolicy: firewallPolicyName != '' ? {
      id: firewallPolicyResourceId
    } : null
    ipConfigurations: [
      {
        name: 'azureFirewallIpConfig'
        properties: {
          subnet: {
            id: firewallSubnet.id
          }
          publicIPAddress: {
            id: publicIp.outputs.resourceId
          }
        }
      }
    ]
  }
}

output firewallId string = firewall.id
output publicIpId string = publicIp.outputs.resourceId
output firewallPolicyId string = firewallPolicyName != '' ? firewallPolicyResourceId : ''
