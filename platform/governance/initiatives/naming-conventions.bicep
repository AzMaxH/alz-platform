targetScope = 'managementGroup'

type NamingRule = {
  resourceType: string
  namePattern: string
}

@description('Optional naming rules for specific resource types. Each rule uses wildcard matching (Azure Policy `like`).')
param namingRules NamingRule[] = []

var typedPolicyRefs = [for (rule, i) in namingRules: {
  policyDefinitionReferenceId: 'naming-${i}'
  policyDefinitionId: typedNamingPolicies[i].id
  parameters: {
    resourceType: {
      value: rule.resourceType
    }
    namePattern: {
      value: rule.namePattern
    }
  }
}]

resource rgNamingPolicy 'Microsoft.Authorization/policyDefinitions@2021-06-01' = {
  name: 'alz-naming-resourcegroups'
  properties: {
    displayName: 'ALZ - Naming convention (resource groups)'
    description: 'Enforces a naming convention for resource groups.'
    policyType: 'Custom'
    mode: 'All'
    metadata: {
      category: 'Naming'
      version: '1.0.0'
    }
    parameters: {
      namePattern: {
        type: 'String'
        metadata: {
          displayName: 'Name pattern'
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
              field: 'name'
              like: '[parameters(\'namePattern\')]'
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

resource typedNamingPolicies 'Microsoft.Authorization/policyDefinitions@2021-06-01' = [for rule in namingRules: {
  name: 'alz-naming-${uniqueString(rule.resourceType)}'
  properties: {
    displayName: 'ALZ - Naming convention (${rule.resourceType})'
    description: 'Enforces a naming convention for ${rule.resourceType}.'
    policyType: 'Custom'
    mode: 'All'
    metadata: {
      category: 'Naming'
      version: '1.0.0'
    }
    parameters: {
      resourceType: {
        type: 'String'
        metadata: {
          displayName: 'Resource type'
        }
      }
      namePattern: {
        type: 'String'
        metadata: {
          displayName: 'Name pattern'
        }
      }
    }
    policyRule: {
      if: {
        allOf: [
          {
            field: 'type'
            equals: '[parameters(\'resourceType\')]'
          }
          {
            not: {
              field: 'name'
              like: '[parameters(\'namePattern\')]'
            }
          }
        ]
      }
      then: {
        effect: 'deny'
      }
    }
  }
}]

resource initiative 'Microsoft.Authorization/policySetDefinitions@2021-06-01' = {
  name: 'alz-naming-conventions'
  properties: {
    displayName: 'ALZ - Naming conventions'
    description: 'Enforces naming conventions (resource groups + selected resource types).'
    policyType: 'Custom'
    metadata: {
      category: 'Naming'
      version: '1.0.0'
    }
    parameters: {
      resourceGroupNamePattern: {
        type: 'String'
      }
    }
    policyDefinitions: concat(
      [
        {
          policyDefinitionReferenceId: 'naming-resourcegroups'
          policyDefinitionId: rgNamingPolicy.id
          parameters: {
            namePattern: {
              value: '[parameters(\'resourceGroupNamePattern\')]'
            }
          }
        }
      ],
      typedPolicyRefs
    )
  }
}

output initiativeId string = initiative.id
output initiativeName string = initiative.name
