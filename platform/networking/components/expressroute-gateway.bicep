targetScope = 'resourceGroup'

@description('Location for the ExpressRoute gateway resources.')
param location string

@description('Name of the ExpressRoute gateway (virtual network gateway).')
param erGatewayName string

@description('Name of the GatewaySubnet within the hub VNet.')
param gatewaySubnetName string = 'GatewaySubnet'

@description('Name of the hub virtual network (in the same resource group scope as this module).')
param hubVnetName string

@description('ExpressRoute gateway SKU. Example: Standard, HighPerformance, UltraPerformance, ErGw1AZ, ErGw2AZ.')
param skuName string = 'ErGw1AZ'

@description('Whether the gateway is active-active.')
param activeActive bool = false

@description('Whether BGP is enabled.')
param enableBgp bool = true

@description('Public IP name for the gateway.')
param publicIpName string = '${erGatewayName}-pip'

@description('Tags applied to resources.')
param tags object = {}

resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  name: hubVnetName
}

resource gatewaySubnet 'Microsoft.Network/virtualNetworks/subnets@2023-11-01' existing = {
  name: gatewaySubnetName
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

resource erGateway 'Microsoft.Network/virtualNetworkGateways@2023-11-01' = {
  name: erGatewayName
  location: location
  tags: tags
  properties: {
    gatewayType: 'ExpressRoute'
    enableBgp: enableBgp
    activeActive: activeActive
    sku: {
      name: skuName
      tier: skuName
    }
    ipConfigurations: [
      {
        name: 'vnetGatewayConfig'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: gatewaySubnet.id
          }
          publicIPAddress: {
            id: publicIp.outputs.resourceId
          }
        }
      }
    ]
  }
}

output erGatewayId string = erGateway.id
output publicIpId string = publicIp.outputs.resourceId
