targetScope = 'resourceGroup'

@description('Location of the hub networking resources.')
param location string

@description('Virtual network name.')
param vnetName string

@description('Address prefixes for the hub virtual network.')
param addressPrefixes array

type SubnetConfig = {
  name: string
  addressPrefix: string
}

@description('Hub subnets to create.')
param subnets SubnetConfig[]

@description('Tags applied to resources.')
param tags object = {}

resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: addressPrefixes
    }
  }
}

resource vnetSubnets 'Microsoft.Network/virtualNetworks/subnets@2023-11-01' = [for subnet in subnets: {
  parent: vnet
  name: subnet.name
  properties: {
    addressPrefix: subnet.addressPrefix
  }
}]

output vnetId string = vnet.id
output subnetIds array = [for (subnet, i) in subnets: vnetSubnets[i].id]
