targetScope = 'managementGroup'

@description('List of required tag names enforced via Azure Policy on resources and resource groups.')
param requiredTagNames array

var requireTagOnResourcesPolicyId = '/providers/Microsoft.Authorization/policyDefinitions/871b6d14-10aa-478d-b590-94f262ecfa99'
var requireTagOnResourceGroupsPolicyId = '/providers/Microsoft.Authorization/policyDefinitions/96670d01-0a4d-4649-9c89-2d3abc0a5025'

var resourceTagPolicies = [for tagName in requiredTagNames: {
  policyDefinitionReferenceId: 'require-tag-resource-${toLower(tagName)}'
  policyDefinitionId: requireTagOnResourcesPolicyId
  parameters: {
    tagName: {
      value: tagName
    }
  }
}]

var resourceGroupTagPolicies = [for tagName in requiredTagNames: {
  policyDefinitionReferenceId: 'require-tag-rg-${toLower(tagName)}'
  policyDefinitionId: requireTagOnResourceGroupsPolicyId
  parameters: {
    tagName: {
      value: tagName
    }
  }
}]

resource initiative 'Microsoft.Authorization/policySetDefinitions@2021-06-01' = {
  name: 'alz-required-tags'
  properties: {
    displayName: 'ALZ - Required tags'
    description: 'Enforces presence of required tags on resources and resource groups.'
    policyType: 'Custom'
    metadata: {
      category: 'Tags'
      version: '1.0.0'
    }
    policyDefinitions: concat(resourceTagPolicies, resourceGroupTagPolicies)
  }
}

output initiativeId string = initiative.id
output initiativeName string = initiative.name
