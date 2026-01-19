# PSRule

This repository uses PSRule to validate IaC/Bicep.

## Local run

```powershell
Install-Module PSRule -Scope CurrentUser -Force
Install-Module PSRule.Rules.Azure -Scope CurrentUser -Force

Invoke-PSRule -InputPath . -Format File -OutputFormat NUnit3 -OutputPath .\artifacts\psrule.xml
```

Adjust `.psrule/ps-rule.yaml` as rules mature.
