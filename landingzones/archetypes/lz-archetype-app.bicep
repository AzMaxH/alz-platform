targetScope = 'resourceGroup'

@description('Tags applied to the landing zone resources.')
param tags object = {}

// Minimal workload example resource
var storageAccountName = toLower('st${uniqueString(resourceGroup().id)}')

module stg 'br/public:avm/res/storage/storage-account:0.31.0' = {
  name: 'workloadStorage'
  params: {
    name: storageAccountName
    skuName: 'Standard_LRS'
    kind: 'StorageV2'
    allowBlobPublicAccess: false
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
    tags: tags
  }
}

output resourceGroupId string = resourceGroup().id
output storageAccountId string = stg.outputs.resourceId
