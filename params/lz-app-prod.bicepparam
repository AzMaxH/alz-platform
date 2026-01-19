using '../stacks/lz-archetype-app.bicep'

param location = 'westeurope'
param resourceGroupName = 'rg-lz-app-prod'
param tags = {
  environment: 'prod'
  landingZone: 'app'
  platform: 'alz'
}
