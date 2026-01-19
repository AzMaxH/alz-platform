targetScope = 'managementGroup'

@description('Allowed Azure locations for resources. Example: [\'westeurope\', \'northeurope\']')
param allowedLocations array

@description('Allowed Azure locations for resource groups. If empty, defaults to allowedLocations.')
param allowedResourceGroupLocations array = []

var rgAllowed = length(allowedResourceGroupLocations) == 0 ? allowedLocations : allowedResourceGroupLocations

resource allowedLocationsPolicy 'Microsoft.Authorization/policyDefinitions@2021-06-01' = {
  name: 'alz-allowed-locations-resources'
  properties: {
    displayName: 'ALZ - Allowed locations (resources)'
    description: 'Restrict resource deployments to an approved set of Azure regions.'
    policyType: 'Custom'
    mode: 'All'
    metadata: {
      category: 'General'
      version: '1.0.0'
    }
    parameters: {
      listOfAllowedLocations: {
        type: 'Array'
        metadata: {
          displayName: 'Allowed locations'
        }
      }
    }
    policyRule: {
      if: {
        allOf: [
          {
            field: 'location'
            exists: true
          }
          {
            not: {
              field: 'location'
              in: '[parameters(\'listOfAllowedLocations\')]'
            }
          }
        ]
      }
      then: {
        effect: 'deny'
      }
    }
  }
}

resource allowedResourceGroupLocationsPolicy 'Microsoft.Authorization/policyDefinitions@2021-06-01' = {
  name: 'alz-allowed-locations-resourcegroups'
  properties: {
    displayName: 'ALZ - Allowed locations (resource groups)'
    description: 'Restrict resource group creation to an approved set of Azure regions.'
    policyType: 'Custom'
    mode: 'All'
    metadata: {
      category: 'General'
      version: '1.0.0'
    }
    parameters: {
      listOfAllowedLocations: {
        type: 'Array'
        metadata: {
          displayName: 'Allowed locations'
        }
      }
    }
    policyRule: {
      if: {
        allOf: [
          {
            field: 'type'
            equals: 'Microsoft.Resources/subscriptions/resourceGroups'
          }
          {
            not: {
              field: 'location'
              in: '[parameters(\'listOfAllowedLocations\')]'
            }
          }
        ]
      }
      then: {
        effect: 'deny'
      }
    }
  }
}

resource initiative 'Microsoft.Authorization/policySetDefinitions@2021-06-01' = {
  name: 'alz-location-restrictions'
  properties: {
    displayName: 'ALZ - Location restrictions'
    description: 'Restricts resource and resource group deployments to approved Azure regions.'
    policyType: 'Custom'
    metadata: {
      category: 'General'
      version: '1.0.0'
    }
    parameters: {
      listOfAllowedLocations: {
        type: 'Array'
        metadata: {
          displayName: 'Allowed locations'
        }
      }
      listOfAllowedResourceGroupLocations: {
        type: 'Array'
        metadata: {
          displayName: 'Allowed locations (resource groups)'
        }
      }
    }
    policyDefinitions: [
      {
        policyDefinitionReferenceId: 'allowed-locations-resources'
        policyDefinitionId: allowedLocationsPolicy.id
        parameters: {
          listOfAllowedLocations: {
            value: '[parameters(\'listOfAllowedLocations\')]'
          }
        }
      }
      {
        policyDefinitionReferenceId: 'allowed-locations-resourcegroups'
        policyDefinitionId: allowedResourceGroupLocationsPolicy.id
        parameters: {
          listOfAllowedLocations: {
            value: '[parameters(\'listOfAllowedResourceGroupLocations\')]'
          }
        }
      }
    ]
  }
}

output initiativeId string = initiative.id
output initiativeName string = initiative.name
output allowedLocationsEcho array = allowedLocations
output allowedResourceGroupLocationsEcho array = rgAllowed
