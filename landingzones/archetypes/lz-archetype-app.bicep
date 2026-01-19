targetScope = 'resourceGroup'

@description('Tags applied to the landing zone resources.')
param tags object = {}

// Minimal workload example resource
var storageAccountName = toLower('st${uniqueString(resourceGroup().id)}')

resource stg 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: resourceGroup().location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  tags: tags
  properties: {
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    supportsHttpsTrafficOnly: true
  }
}

output resourceGroupId string = resourceGroup().id
output storageAccountId string = stg.id
