targetScope = 'resourceGroup'

@description('Location for the VPN gateway resources.')
param location string

@description('Name of the VPN gateway.')
param vpnGatewayName string

@description('Name of the GatewaySubnet within the hub VNet.')
param gatewaySubnetName string = 'GatewaySubnet'

@description('Name of the hub virtual network (in the same resource group scope as this module).')
param hubVnetName string

@description('VPN gateway SKU. Example: VpnGw1, VpnGw2AZ.')
param skuName string = 'VpnGw1'

@description('Generation of the VPN gateway.')
@allowed([
  'Generation1'
  'Generation2'
])
param vpnGatewayGeneration string = 'Generation2'

@description('VPN type: RouteBased (recommended) or PolicyBased.')
@allowed([
  'RouteBased'
  'PolicyBased'
])
param vpnType string = 'RouteBased'

@description('Whether the VPN gateway is active-active.')
param activeActive bool = false

@description('Whether BGP is enabled.')
param enableBgp bool = false

@description('Public IP name for the VPN gateway.')
param publicIpName string = '${vpnGatewayName}-pip'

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

resource vpnGateway 'Microsoft.Network/virtualNetworkGateways@2023-11-01' = {
  name: vpnGatewayName
  location: location
  tags: tags
  properties: {
    gatewayType: 'Vpn'
    vpnType: vpnType
    enableBgp: enableBgp
    activeActive: activeActive
    sku: {
      name: skuName
      tier: skuName
    }
    vpnGatewayGeneration: vpnGatewayGeneration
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

output vpnGatewayId string = vpnGateway.id
output publicIpId string = publicIp.outputs.resourceId
