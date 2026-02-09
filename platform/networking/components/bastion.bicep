targetScope = 'resourceGroup'

@description('Location for Bastion resources.')
param location string

@description('Name of Azure Bastion host.')
param bastionName string

@description('Name of the hub virtual network (in the same resource group scope as this module).')
param hubVnetName string

@description('Name of the Bastion subnet (must be AzureBastionSubnet).')
param bastionSubnetName string = 'AzureBastionSubnet'

@description('Public IP name for Bastion.')
param publicIpName string = '${bastionName}-pip'

@description('Bastion SKU. Basic or Standard.')
@allowed([
  'Basic'
  'Standard'
])
param skuName string = 'Standard'

@description('Tags applied to resources.')
param tags object = {}

resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  name: hubVnetName
}

resource bastionSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-11-01' existing = {
  name: bastionSubnetName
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

resource bastion 'Microsoft.Network/bastionHosts@2023-11-01' = {
  name: bastionName
  location: location
  tags: tags
  sku: {
    name: skuName
  }
  properties: {
    ipConfigurations: [
      {
        name: 'bastionIpConfig'
        properties: {
          subnet: {
            id: bastionSubnet.id
          }
          publicIPAddress: {
            id: publicIp.outputs.resourceId
          }
        }
      }
    ]
  }
}

output bastionId string = bastion.id
output publicIpId string = publicIp.outputs.resourceId
