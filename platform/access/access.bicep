targetScope = 'subscription'

@description('Location (not used currently, reserved for future use).')
param location string = deployment().location

@description('Common tags.')
param tags object = {}

// Placeholder module for access (RBAC, PIM-ready assignments, etc.).
// Role assignments usually require principal/object IDs and careful scoping.

output locationEcho string = location
output tagsEcho object = tags
output subscriptionId string = subscription().subscriptionId
