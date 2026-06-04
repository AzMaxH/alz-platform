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
- `landingzones/` : patterns de landing zones (parfois appelés *archetypes*) : des modèles réutilisables pour déployer un workload selon un standard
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

#### "Default" Hub

Dans ce repo, le terme *archetype* désigne un **modèle de déploiement réutilisable**. Si tu préfères une approche "default", l’équivalent côté plateforme est le **Hub par défaut** :
- 1 resource group `hub`
- 1 virtual network `hub`
- 1 subnet `GatewaySubnet` (pour VPN / ExpressRoute)

Les composants optionnels (VPN Gateway, ER Gateway, Bastion, Firewall, DNS zones) sont activables via paramètres et sections balisées dans les fichiers.

#### Guide d'activation (réseau / sécurité)

Ce repo est construit pour que tu puisses activer/désactiver les briques **via les fichiers** `params/hub-*.bicepparam` (prod/nonprod/default).

Principe :
- Le VNet Hub est déployé en premier.
- Les composants optionnels sont conditionnels (params `enable*`).
- Certaines briques exigent des subnets **avec des noms imposés** par Azure.

##### 1) GatewaySubnet (pré-requis VPN / ExpressRoute)

Ce subnet est **obligatoire** pour un VPN Gateway ou un ExpressRoute Gateway.

- Paramètres :
	- `ensureGatewaySubnet = true` (par défaut)
	- `gatewaySubnetPrefix = '10.x.255.0/27'` (adapter au plan d'adressage)
- Si `GatewaySubnet` est déjà présent dans `hubSubnets`, il ne sera pas dupliqué.

Recommandations :
- Taille : au minimum `/27` (souvent `/27` ou `/26` selon besoins).

##### 2) VPN Gateway (ER ou VPN)

Active le VPN Gateway (site-to-site / point-to-site selon ce que tu ajoutes ensuite) :
- `enableVpnGateway = true`
- `vpnGatewayName = 'vpngw-...'
- Pré-requis : `GatewaySubnet` (voir ci-dessus)

Note : ce repo déploie le gateway. Les connexions (local network gateways, connections, P2S config) pourront être ajoutées ensuite selon ton besoin.

##### 3) ExpressRoute Gateway

Active l'ExpressRoute Gateway :
- `enableExpressRouteGateway = true`
- `expressRouteGatewayName = 'ergw-...'
- Pré-requis : `GatewaySubnet`

Conseil : évite d'activer VPN et ER en même temps sauf si tu sais précisément pourquoi (capacité, coûts, complexité).

##### 4) Azure Bastion

Active Bastion :
- `enableBastion = true`
- `bastionName = 'bas-...'
- Pré-requis : ajouter un subnet **nommé exactement** `AzureBastionSubnet` dans `hubSubnets`

Recommandations :
- Taille subnet : souvent `/26`.

##### 5) Azure Firewall

Active Azure Firewall :
- `enableAzureFirewall = true`
- `azureFirewallName = 'afw-...'
- (optionnel) `azureFirewallPolicyName = 'afwp-...'` (vide = pas de policy)
- Pré-requis : ajouter un subnet **nommé exactement** `AzureFirewallSubnet` dans `hubSubnets`

Recommandations :
- Taille subnet : au moins `/26`.

##### 6) DNS Zones (privées + publiques)

Active les zones DNS :

- Private DNS (avec lien VNet) :
	- `enablePrivateDns = true`
	- `privateDnsZoneNames = [ 'privatelink.blob.core.windows.net', ... ]`
- Public DNS :
	- `enablePublicDns = true`
	- `publicDnsZoneNames = [ 'example.com', ... ]`

Notes :
- Les zones Private DNS sont **liées au VNet Hub**.
- Pour le Public DNS, tu peux préférer un resource group dédié "dns" selon ton organisation.

##### Exemple minimal (activer Bastion + Firewall)

Dans ton `params/hub-<env>.bicepparam` :

```bicep
param enableBastion = true
param bastionName = 'bas-weu-sec-lz-hub-nonprod-01'

param enableAzureFirewall = true
param azureFirewallName = 'afw-weu-sec-lz-hub-nonprod-01'

// Assure-toi que ces subnets existent dans hubSubnets :
// - AzureBastionSubnet
// - AzureFirewallSubnet
```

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
- Déploiement hub (connectivity) : `.github/workflows/deploy-hub-stack.yml` (OIDC via `azure/login`)
- Déploiement gouvernance (Management Group) : `.github/workflows/deploy-platform-governance-stack.yml`
- Déploiement gouvernance (Subscription assignments) : `.github/workflows/deploy-subscription-governance-assignments-stack.yml`

### Pattern recommandé (infra-only, cloisonné)

Objectif : pouvoir déployer **uniquement la plateforme** (gouvernance + connectivité + baselines) ici, et laisser les **projets/workloads** dans d'autres repos.

- Pipeline MG (gouvernance) : déploie les **initiatives + assignments** au scope du Management Group d'environnement (prod/nonprod/sandbox)
- Pipeline SUB (connectivity) : déploie le hub réseau dans la subscription Connectivity
- Pipeline SUB (governance assignments) : assigne les initiatives au scope subscription (cas particuliers, sandbox, exceptions, etc.)

Conseil : utiliser des **GitHub Environments** distincts par cible (ex: `mg-prod`, `sub-connectivity-prod`, `sub-lz-prod`, `sub-sandbox`, `sub-security`, `sub-identity`) pour isoler les secrets/approbations.

### Déploiement multi-cibles (mapping)

Pour garder un déploiement simple et répétable (sans pipeline monolithe), ce repo fournit un mapping des cibles :

- Mapping : `deploy/targets.yaml`
- Helper optionnel (déclenchement via GitHub CLI) : `scripts/trigger-deploy.ps1`

Pour rester cohérent avec la convention de nommage du repo, le mapping peut utiliser des identifiants de cibles au format :
`<type>-<region>-<categorie>-<projet>-<precision?>-<env>-<nn>`

Recommandation : utiliser des trigrammes pour `env` :
- `npd` (nonprod)
- `prd` (prod)
- `sbx` (sandbox)

Exemples de cibles (GitHub Environment et/ou identifiant) :
- `sub-weu-infra-lz-hub-npd-01`
- `sub-weu-infra-lz-app-prd-01`
- `sub-weu-infra-lz-sandbox-sbx-01`
- `sub-weu-sec-lz-security-shared-01`
- `sub-weu-infra-lz-identity-shared-01`

Exemples (local, optionnel) :

```powershell
# Prérequis: gh + yq

# Gouvernance MG (prod)
./scripts/trigger-deploy.ps1 -Scope mg -Name prod

# Hub connectivity (nonprod)
./scripts/trigger-deploy.ps1 -Scope sub -Name sub-weu-infra-lz-hub-npd-01
```

Secrets attendus (GitHub) :
- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`
