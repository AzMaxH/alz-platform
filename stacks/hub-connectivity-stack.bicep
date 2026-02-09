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

// =============================
// Default hub baseline
// =============================

@description('Ensure the VNet contains the required GatewaySubnet (for VPN/ER gateways).')
param ensureGatewaySubnet bool = true

@description('Address prefix for GatewaySubnet.')
param gatewaySubnetPrefix string = '10.0.255.0/27'

// =============================
// Optional hub components (toggle on/off)
// =============================

@description('Enable VPN gateway deployment (requires GatewaySubnet).')
param enableVpnGateway bool = false

@description('VPN gateway name.')
param vpnGatewayName string = ''

@description('Enable ExpressRoute gateway deployment (requires GatewaySubnet).')
param enableExpressRouteGateway bool = false

@description('ExpressRoute gateway name.')
param expressRouteGatewayName string = ''

@description('Enable Azure Bastion (requires AzureBastionSubnet + Public IP).')
param enableBastion bool = false

@description('Azure Bastion name.')
param bastionName string = ''

@description('Enable Azure Firewall (requires AzureFirewallSubnet + Public IP).')
param enableAzureFirewall bool = false

@description('Azure Firewall name.')
param azureFirewallName string = ''

@description('Optional Azure Firewall Policy name (empty = no policy created).')
param azureFirewallPolicyName string = ''

@description('Enable private DNS zones + link to hub VNet.')
param enablePrivateDns bool = false

@description('Private DNS zone names to create.')
param privateDnsZoneNames array = []

@description('Enable public DNS zones.')
param enablePublicDns bool = false

@description('Public DNS zone names to create.')
param publicDnsZoneNames array = []

@description('Optional Log Analytics workspace name. If empty, no workspace is created.')
param logAnalyticsWorkspaceName string = ''

@description('Common tags.')
param tags object = {}

var baseSubnets = hubSubnets
var subnetNames = [for s in baseSubnets: s.name]
var hasGatewaySubnet = contains(subnetNames, 'GatewaySubnet')

// Inject GatewaySubnet if requested and not already present
var finalSubnets = ensureGatewaySubnet && !hasGatewaySubnet
  ? concat([
      {
        name: 'GatewaySubnet'
        addressPrefix: gatewaySubnetPrefix
      }
    ], baseSubnets)
  : baseSubnets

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
    subnets: finalSubnets
    tags: tags
  }
}

// =============================
// Optional: VPN Gateway (commented guidance)
// - Set enableVpnGateway=true
// - Provide vpnGatewayName
// - Ensure GatewaySubnet prefix has enough space
// =============================

module vpnGateway '../platform/networking/components/vpn-gateway.bicep' = if (enableVpnGateway) {
  scope: hubRg
  params: {
    location: location
    vpnGatewayName: vpnGatewayName
    hubVnetName: hubVnetName
    tags: tags
  }
}

// =============================
// Optional: ExpressRoute Gateway
// - Set enableExpressRouteGateway=true
// - Provide expressRouteGatewayName
// =============================

module erGateway '../platform/networking/components/expressroute-gateway.bicep' = if (enableExpressRouteGateway) {
  scope: hubRg
  params: {
    location: location
    erGatewayName: expressRouteGatewayName
    hubVnetName: hubVnetName
    tags: tags
  }
}

// =============================
// Optional: Azure Bastion
// - Set enableBastion=true
// - Provide bastionName
// - Add subnet AzureBastionSubnet in hubSubnets (AVM VNet module will create it)
// =============================

module bastion '../platform/networking/components/bastion.bicep' = if (enableBastion) {
  scope: hubRg
  params: {
    location: location
    bastionName: bastionName
    hubVnetName: hubVnetName
    tags: tags
  }
}

// =============================
// Optional: Azure Firewall
// - Set enableAzureFirewall=true
// - Provide azureFirewallName
// - Add subnet AzureFirewallSubnet in hubSubnets
// =============================

module firewall '../platform/networking/components/azure-firewall.bicep' = if (enableAzureFirewall) {
  scope: hubRg
  params: {
    location: location
    firewallName: azureFirewallName
    firewallPolicyName: azureFirewallPolicyName
    hubVnetName: hubVnetName
    tags: tags
  }
}

// =============================
// Optional: DNS zones
// - Private zones are created in this RG and linked to hub VNet
// - Public zones are created in this RG (you may prefer a dedicated DNS RG)
// =============================

module dns '../platform/networking/dns/dns-zones.bicep' = if (enablePrivateDns || enablePublicDns) {
  scope: hubRg
  params: {
    enablePrivateDns: enablePrivateDns
    privateZoneNames: privateDnsZoneNames
    enablePublicDns: enablePublicDns
    publicZoneNames: publicDnsZoneNames
    hubVnetName: hubVnetName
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
output vpnGatewayId string = enableVpnGateway ? (vpnGateway.?outputs.vpnGatewayId ?? '') : ''
output expressRouteGatewayId string = enableExpressRouteGateway ? (erGateway.?outputs.erGatewayId ?? '') : ''
output bastionId string = enableBastion ? (bastion.?outputs.bastionId ?? '') : ''
output azureFirewallId string = enableAzureFirewall ? (firewall.?outputs.firewallId ?? '') : ''
output privateDnsZoneIds array = (enablePrivateDns || enablePublicDns) ? (dns.?outputs.privateZoneIds ?? []) : []
output publicDnsZoneIds array = (enablePrivateDns || enablePublicDns) ? (dns.?outputs.publicZoneIds ?? []) : []
