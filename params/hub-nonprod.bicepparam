using '../stacks/hub-connectivity-stack.bicep'

param location = 'westeurope'
// Naming: <type>-<region>-<categorie>-<projet>-<precision?>-<env>-<nn>
param hubResourceGroupName = 'rg-weu-infra-lz-hub-nonprod-01'
param hubVnetName = 'vnet-weu-infra-lz-hub-nonprod-01'
param hubAddressPrefixes = [
  '10.10.0.0/16'
]
param hubSubnets = [
  {
    name: 'AzureFirewallSubnet'
    addressPrefix: '10.10.0.0/26'
  }
  {
    name: 'snet-weu-infra-lz-shared-nonprod-01'
    addressPrefix: '10.10.1.0/24'
  }
]

// Default hub requirement: gateway subnet for VPN/ER
param ensureGatewaySubnet = true
param gatewaySubnetPrefix = '10.10.255.0/27'

// Optional components (toggle to true + set names)
param enableVpnGateway = false
param vpnGatewayName = 'vpngw-weu-infra-lz-hub-nonprod-01'

param enableExpressRouteGateway = false
param expressRouteGatewayName = 'ergw-weu-infra-lz-hub-nonprod-01'

param enableBastion = false
param bastionName = 'bas-weu-sec-lz-hub-nonprod-01'

param enableAzureFirewall = false
param azureFirewallName = 'afw-weu-sec-lz-hub-nonprod-01'
param azureFirewallPolicyName = ''

param enablePrivateDns = false
param privateDnsZoneNames = []

param enablePublicDns = false
param publicDnsZoneNames = []
param logAnalyticsWorkspaceName = 'law-weu-ops-lz-hub-nonprod-01'
param tags = {
  // Functional (ops)
  env: 'nonprod'
  region: 'weu'
  project: 'lz'
  workload: 'hub'

  // Ownership
  owner: 'tbd'
  opsteam: 'tbd'

  // Accounting
  costcenter: 'tbd'
  department: 'tbd'
  businessunit: 'tbd'

  // Classification (optional but recommended)
  criticality: 'medium'
  confidentiality: 'internal'

  // Traceability
  repo: 'https://github.com/AzMaxH/alz-platform'
}
