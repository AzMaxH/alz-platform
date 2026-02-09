targetScope = 'resourceGroup'

@description('Create private DNS zones and link them to the hub VNet.')
param enablePrivateDns bool = false

@description('Private DNS zone names to create.')
param privateZoneNames array = []

@description('Create public DNS zones.')
param enablePublicDns bool = false

@description('Public DNS zone names to create.')
param publicZoneNames array = []

@description('Name of the hub virtual network used for private DNS links (in the same resource group scope as this module).')
param hubVnetName string

@description('Tags applied to resources.')
param tags object = {}

resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  name: hubVnetName
}

module privateDnsZones 'br/public:avm/res/network/private-dns-zone:0.8.0' = [for zoneName in privateZoneNames: if (enablePrivateDns) {
  name: 'pdns-${uniqueString(resourceGroup().id, zoneName)}'
  params: {
    name: zoneName
    location: 'global'
    tags: tags
    virtualNetworkLinks: [
      {
        name: 'hub-link'
        virtualNetworkResourceId: vnet.id
        registrationEnabled: false
        location: 'global'
        tags: tags
      }
    ]
  }
}]

module publicDnsZones 'br/public:avm/res/network/dns-zone:0.2.0' = [for zoneName in publicZoneNames: if (enablePublicDns) {
  name: 'dns-${uniqueString(resourceGroup().id, zoneName)}'
  params: {
    name: zoneName
    location: 'global'
    tags: tags
  }
}]

output privateZoneIds array = [for (zoneName, i) in (enablePrivateDns ? privateZoneNames : []): privateDnsZones[i].?outputs.resourceId ?? '']
output publicZoneIds array = [for (zoneName, i) in (enablePublicDns ? publicZoneNames : []): publicDnsZones[i].?outputs.resourceId ?? '']
