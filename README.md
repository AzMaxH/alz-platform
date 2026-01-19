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

Compiler les stacks (recommandé : sortir les JSON dans un dossier dédié pour éviter de polluer le repo) :

```powershell
az bicep build --file .\stacks\hub-connectivity-stack.bicep --outdir .\.generated
az bicep build --file .\stacks\platform-governance-stack.bicep --outdir .\.generated
az bicep build --file .\stacks\lz-archetype-app.bicep --outdir .\.generated
```

Compiler les paramètres :

```powershell
az bicep build-params --file .\params\hub-nonprod.bicepparam --outdir .\.generated
az bicep build-params --file .\params\hub-prod.bicepparam --outdir .\.generated
az bicep build-params --file .\params\lz-app-prod.bicepparam --outdir .\.generated
az bicep build-params --file .\params\platform-governance-prod.bicepparam --outdir .\.generated
az bicep build-params --file .\params\platform-governance-nonprod.bicepparam --outdir .\.generated
az bicep build-params --file .\params\platform-governance-sandbox.bicepparam --outdir .\.generated
az bicep build-params --file .\params\subscription-governance-app1-prod.bicepparam --outdir .\.generated
```

Note : on garde les sources (`*.bicep`, `*.bicepparam`) dans Git. Les JSON générés sont ignorés via `.gitignore`.

## Déploiements

## Convention de nommage

Format : `<type>-<region>-<categorie>-<projet>-<precision?>-<env>-<nn>`

- `type` : préfixe ressource (ex: `rg`, `vnet`, `snet`, `kv`, `law`)
- `region` : code court (ex: `weu`, `frc`, `uks`)
- `categorie` : famille (ex: `infra`, `sec`, `ops`)
- `projet` : identifiant court (ex: `gencode`, `lz`)
- `precision` : optionnel (ex: `hub`, `shared`, `app`)
- `env` : `dev`, `test`, `prod`, `hub`, `shared`, `nonprod`...
- `nn` : compteur (`01`, `02`, ...)

Exceptions courantes :
- Certains noms Azure sont imposés (ex: `AzureFirewallSubnet`).

## Tags (recommandés / à rendre obligatoires)

Microsoft recommande une stratégie de tags structurée (fonctionnel, classification, accounting, ownership) et l’usage de politiques Azure Policy pour l’enforcement.

Set de base (souvent utilisé en coûts/ops) :
- `env`, `region`, `project`, `workload`
- `owner`, `opsteam`
- `costcenter`, `department`, `businessunit`

Souvent ajoutés pour gouvernance :
- `criticality`, `confidentiality`
- `repo`

Important : ne jamais mettre d’informations sensibles dans les tags (ils sont en texte clair).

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

Le template déploie une initiative Azure Policy **Required tags** au scope Management Group (deny), basée sur des policies built-in.
La liste des tags requis est paramétrable via `requiredTagNames` et l’enforcement via `policyEnforcementMode`.

Depuis la modularisation, le même stack peut aussi déployer :
- **Naming conventions** (resource groups + types optionnels)
- **Location restrictions** (allowed locations pour resources + RG)

```powershell
az deployment mg create \
	--management-group-id <MG_ID> \
	--name platform-governance \
	--location westeurope \
	--template-file .\stacks\platform-governance-stack.bicep \
	--parameters managementGroupId=<MG_ID> policyEnforcementMode=Default

#### Gouvernance par environnement (prod / nonprod / sandbox)

Les restrictions ne sont pas forcément identiques selon l’environnement. Le pattern recommandé est :
- Déployer les **initiatives + assignments** au scope du **Management Group d’environnement** (ex: `alz-prod`, `alz-nonprod`, `alz-sandbox`) via des fichiers `*.bicepparam` dédiés.

Exemples :

```powershell
az deployment mg create \
	--management-group-id alz-prod \
	--name platform-governance-prod \
	--location westeurope \
	--template-file .\stacks\platform-governance-stack.bicep \
	--parameters @.\params\platform-governance-prod.bicepparam

az deployment mg create \
	--management-group-id alz-nonprod \
	--name platform-governance-nonprod \
	--location westeurope \
	--template-file .\stacks\platform-governance-stack.bicep \
	--parameters @.\params\platform-governance-nonprod.bicepparam

az deployment mg create \
	--management-group-id alz-sandbox \
	--name platform-governance-sandbox \
	--location westeurope \
	--template-file .\stacks\platform-governance-stack.bicep \
	--parameters @.\params\platform-governance-sandbox.bicepparam
```

#### Variantes par subscription (si besoin)

Quand une subscription doit avoir des règles **différentes** (souvent plus strictes), vous pouvez ajouter des **assignments au scope subscription**
en réutilisant les initiatives déployées dans le MG d’environnement.

```powershell
az deployment sub create \
	--subscription <SUBSCRIPTION_ID> \
	--name governance-sub-app1-prod \
	--location westeurope \
	--template-file .\stacks\subscription-governance-assignments-stack.bicep \
	--parameters @.\params\subscription-governance-app1-prod.bicepparam
```

Note : si vous devez rendre une subscription **moins restrictive** que son MG (ex: autoriser une région non permise au MG), il faut passer par des **policy exemptions** sur l’assignment parent (MG), puis réassigner au scope subscription.
```

## CI/CD

- Validation : `.github/workflows/validate-bicep.yml`
- Déploiement hub : `.github/workflows/deploy-hub-stack.yml` (OIDC via `azure/login`)

Secrets attendus (GitHub) :
- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`
