# GitHub-Einstellungen fuer home_kind_app

Verwaltet per Terraform:

| Was                                                              | Ressource                                                                                 |
| ---------------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| Merge nach `main` nur per PR mit gruenen Checks, kein Force-Push | `github_repository_ruleset`                                                               |
| Environment `production` mit Freigabe, nur von `main`            | `github_repository_environment` + `..._deployment_policy`                                 |
| Erlaubte Actions, `GITHUB_TOKEN` nur lesend                      | `github_actions_repository_permissions`, `github_workflow_repository_permissions`         |
| Dependabot-Warnungen und Sicherheits-PRs                         | `github_repository_vulnerability_alerts`, `github_repository_dependabot_security_updates` |
| Repository-Variablen                                             | `github_actions_variable`                                                                 |

Das Repo selbst wird nur gelesen (`data`), damit `terraform destroy` es nie loeschen kann.

## Ausfuehren

Von Hand auf dem Mac, **nicht** aus der Pipeline:

```bash
# (source ../.arc-token && terraform apply)
terraform init
cd /github
GITHUB_TOKEN=$(cat ../.arc-token) terraform plan
GITHUB_TOKEN=$(cat ../.arc-token) terraform apply)
```

## In die .gitignore des Repos

```
**/infra/github/.terraform/
**/infra/github/*.tfstate
**/infra/github/*.tfstate.*
**/infra/github/terraform.tfvars
```

`.terraform.lock.hcl` dagegen committen.
