using '../stacks/lz-archetype-app.bicep'

param location = 'westeurope'
// Naming: <type>-<region>-<categorie>-<projet>-<precision?>-<env>-<nn>
param resourceGroupName = 'rg-weu-infra-lz-app-prod-01'
param tags = {
  // Functional (ops)
  env: 'prod'
  region: 'weu'
  project: 'lz'
  workload: 'app'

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
