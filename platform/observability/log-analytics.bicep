targetScope = 'resourceGroup'

@description('Location of the Log Analytics Workspace.')
param location string

@description('Workspace name.')
param workspaceName string

@description('Retention in days.')
@minValue(30)
@maxValue(730)
param retentionInDays int = 30

@description('Tags applied to resources.')
param tags object = {}

module workspace 'br/public:avm/res/operational-insights/workspace:0.15.0' = {
  name: 'logAnalytics'
  params: {
    name: workspaceName
    location: location
    dataRetention: retentionInDays
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
    }
    tags: tags
  }
}

output workspaceId string = workspace.outputs.resourceId
output customerId string = workspace.outputs.logAnalyticsWorkspaceId
