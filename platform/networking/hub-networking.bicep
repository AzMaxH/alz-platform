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

module vnet 'br/public:avm/res/network/virtual-network:0.7.2' = {
  name: 'hubVnet'
  params: {
    name: vnetName
    location: location
    addressPrefixes: addressPrefixes
    subnets: [for s in subnets: {
      name: s.name
      addressPrefix: s.addressPrefix
    }]
    tags: tags
  }
}

output vnetId string = vnet.outputs.resourceId
output subnetIds array = vnet.outputs.subnetResourceIds
