# alz-platform
# alz-platform  [![Platform](https://img.shields.io/badge/Platform-Hub%20%26%20Spoke-blue)](https://aka.ms/alz) [![Bicep](https://img.shields.io/badge/Bicep-v0.29-blueviolet?logo=bicep)](https://learn.microsoft.com/azure/azure-resource-manager/bicep/) [![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
# alz-platform

[![Platform](https://img.shields.io/badge/Platform-Hub%20%26%20Spoke-blue)](https://aka.ms/alz)
[![Bicep](https://img.shields.io/badge/Bicep-v0.29-blueviolet?logo=bicep)](https://learn.microsoft.com/azure/azure-resource-manager/bicep/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

Skeleton ALZ (Azure Landing Zones) orienté **Bicep** pour industrialiser :
- une **plateforme** commune (hub + gouvernance + observabilité + accès)
- des **archetypes** de landing zones applicatives
- des **Deployment Stacks** (ou déploiements classiques) pilotés par paramètres `*.bicepparam`

## Structure

- `.github/workflows/` : CI (validation) + CD (déploiement)
- `platform/` : modules communs (gouvernance, réseau, observabilité, accès)
- `landingzones/` : archetypes de LZ (sandbox, sap, etc.)
- `stacks/` : entrypoints “stack” (templates Bicep appelés par CI/CD)
- `params/` : paramètres par environnement (`*.bicepparam` avec `using`)
- `tests/` : squelettes Pester + helper What-If
- `.psrule/` : règles PSRule pour valider Bicep/IaC

## Prérequis (local)

- Azure CLI (`az`)
- Bicep CLI (`az bicep install` ou bicep standalone)
- PowerShell 7+ (optionnel : PSRule/Pester)

## Validation (local)

Compiler les stacks :

```powershell
bicep build .\stacks\hub-connectivity-stack.bicep
bicep build .\stacks\platform-governance-stack.bicep
bicep build .\stacks\lz-archetype-app.bicep
```

Compiler les paramètres :

```powershell
bicep build-params .\params\hub-nonprod.bicepparam
bicep build-params .\params\hub-prod.bicepparam
bicep build-params .\params\lz-app-prod.bicepparam
```

## Déploiements

### Hub (subscription scope)

Déploiement classique (ARM deployment) :

```powershell
az deployment sub create \
	--name hub-nonprod \
	--location westeurope \
	--template-file .\stacks\hub-connectivity-stack.bicep \
	--parameters @.\params\hub-nonprod.bicepparam
```

Déploiement via **Deployment Stacks** (si `az stack` est disponible) :

```powershell
az stack sub create \
	--name hub-nonprod \
	--location westeurope \
	--template-file .\stacks\hub-connectivity-stack.bicep \
	--parameters @.\params\hub-nonprod.bicepparam \
	--deny-settings-mode none
```

### Gouvernance (management group scope)

Le template est prêt pour être étendu (policies/initiatives/assignments).

```powershell
az deployment mg create \
	--management-group-id <MG_ID> \
	--name platform-governance \
	--location westeurope \
	--template-file .\stacks\platform-governance-stack.bicep \
	--parameters managementGroupId=<MG_ID>
```

## CI/CD

- Validation : `.github/workflows/validate-bicep.yml`
- Déploiement hub : `.github/workflows/deploy-hub-stack.yml` (OIDC via `azure/login`)

Secrets attendus (GitHub) :
- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`
