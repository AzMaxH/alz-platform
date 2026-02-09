using '../stacks/hub-connectivity-stack.bicep'

// "Default" hub: RG + VNet + GatewaySubnet

param location = 'westeurope'
param hubResourceGroupName = 'rg-weu-infra-lz-hub-default-01'
param hubVnetName = 'vnet-weu-infra-lz-hub-default-01'

param hubAddressPrefixes = [
  '10.20.0.0/16'
]

// Base subnets for the hub VNet.
// GatewaySubnet is injected automatically (ensureGatewaySubnet=true)
param hubSubnets = [
  // Firewall subnet (optional feature) - keep it if you plan to enable Azure Firewall
  {
    name: 'AzureFirewallSubnet'
    addressPrefix: '10.20.0.0/26'
  }

  // Shared subnet (example)
  {
    name: 'snet-weu-infra-lz-shared-default-01'
    addressPrefix: '10.20.1.0/24'
  }

  // Bastion subnet (optional feature) - required if enableBastion=true
  {
    name: 'AzureBastionSubnet'
    addressPrefix: '10.20.2.0/26'
  }
]

param ensureGatewaySubnet = true
param gatewaySubnetPrefix = '10.20.255.0/27'

// Optional components toggles (set to true + fill names)
param enableVpnGateway = false
param vpnGatewayName = 'vpngw-weu-infra-lz-hub-default-01'

param enableExpressRouteGateway = false
param expressRouteGatewayName = 'ergw-weu-infra-lz-hub-default-01'

param enableBastion = false
param bastionName = 'bas-weu-sec-lz-hub-default-01'

param enableAzureFirewall = false
param azureFirewallName = 'afw-weu-sec-lz-hub-default-01'
param azureFirewallPolicyName = ''

param enablePrivateDns = false
param privateDnsZoneNames = [
  // 'privatelink.blob.core.windows.net'
  // 'privatelink.vaultcore.azure.net'
]

param enablePublicDns = false
param publicDnsZoneNames = [
  // 'example.com'
]

param logAnalyticsWorkspaceName = ''

param tags = {
  env: 'default'
  region: 'weu'
  project: 'lz'
  workload: 'hub'
  owner: 'tbd'
  opsteam: 'tbd'
  costcenter: 'tbd'
  department: 'tbd'
  businessunit: 'tbd'
  repo: 'https://github.com/AzMaxH/alz-platform'
}
