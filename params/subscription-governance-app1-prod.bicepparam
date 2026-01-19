using '../stacks/subscription-governance-assignments-stack.bicep'

// Assign initiatives at subscription scope with PROD-specific parameters.
// Deploy command sets the target subscription: --subscription <SUB_ID>

// This is the MG where the initiatives were deployed (typically your PROD MG).
param initiativeManagementGroupId = 'alz-prod'

// Optional suffix to avoid name collisions if you do multiple assignments per subscription.
param assignmentNameSuffix = 'app1'

param deployTaggingPolicies = true
param deployNamingPolicies = true
param deployLocationRestrictions = true

// Subscription-level restriction can be narrower than MG-level (intersection effect).
param allowedLocations = [
  'westeurope'
]

param resourceGroupNamePattern = 'rg-*-*-*-prod-*'

param policyEnforcementMode = 'Default'
