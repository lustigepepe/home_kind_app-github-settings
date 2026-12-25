# Das Repo selbst wird NICHT von Terraform verwaltet, nur gelesen.
# So kann ein "terraform destroy" das Repo niemals loeschen.
data "github_repository" "app" {
  name = var.repository
}

data "github_user" "reviewer" {
  for_each = toset(var.prod_reviewers)
  username = each.value
}

# ---------------------------------------------------------------------------
# 1. Ruleset fuer main: Merge nur per Pull Request und nur mit gruenen Checks
# ---------------------------------------------------------------------------
resource "github_repository_ruleset" "main" {
  name        = "main"
  repository  = data.github_repository.app.name
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  dynamic "bypass_actors" {
    for_each = var.allow_admin_bypass ? [1] : []
    content {
      actor_id    = 5 # Repository-Rolle "admin"
      actor_type  = "RepositoryRole"
      bypass_mode = "always"
    }
  }

  rules {
    deletion         = true # main darf nicht geloescht werden
    non_fast_forward = true # kein Force-Push

    pull_request {
      # 0, weil du allein arbeitest: GitHub laesst dich deinen eigenen PR nicht approven.
      required_approving_review_count   = 0
      dismiss_stale_reviews_on_push     = true
      required_review_thread_resolution = true
      allowed_merge_methods             = ["merge", "squash"]
    }

    required_status_checks {
      # PR muss mit dem aktuellen Stand von main getestet sein
      strict_required_status_checks_policy = true

      dynamic "required_check" {
        for_each = toset(var.required_checks)
        content {
          context = required_check.value
        }
      }
    }
  }
}

# ---------------------------------------------------------------------------
# 2. Environment production: Stufe 11 (Manual Approval) vor Stufe 12
# ---------------------------------------------------------------------------
resource "github_repository_environment" "production" {
  repository  = data.github_repository.app.name
  environment = "production"

  # false, sonst kannst du als einziger Reviewer deinen eigenen Lauf nicht freigeben
  prevent_self_review = false
  # Auch Admins muessen freigeben, kein "Bypass"-Knopf
  can_admins_bypass = false

  reviewers {
    users = [for u in data.github_user.reviewer : u.id]
  }

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

# Nur Laeufe auf main duerfen nach production deployen
resource "github_repository_environment_deployment_policy" "production_main" {
  repository     = data.github_repository.app.name
  environment    = github_repository_environment.production.environment
  branch_pattern = "main"
}

# ---------------------------------------------------------------------------
# 3. Actions-Einstellungen
# ---------------------------------------------------------------------------
resource "github_actions_repository_permissions" "app" {
  repository = data.github_repository.app.name
  enabled    = true
  # TODO
  # allowed_actions = "selected"
  allowed_actions = "all"

  # TODO
  # allowed_actions_config {
  #   github_owned_allowed = true
  #   verified_allowed     = true
  #   patterns_allowed     = var.allowed_action_patterns
  # }
}

# GITHUB_TOKEN standardmaessig nur lesend, Schreibrechte vergibt jeder Job selbst
# per "permissions:" (z. B. packages: write fuer den Push nach GHCR)
resource "github_workflow_repository_permissions" "app" {
  repository                       = data.github_repository.app.name
  default_workflow_permissions     = "read"
  can_approve_pull_request_reviews = false
}

# ---------------------------------------------------------------------------
# 4. Dependabot: Warnungen und automatische Sicherheits-PRs
# ---------------------------------------------------------------------------
resource "github_repository_vulnerability_alerts" "app" {
  repository = data.github_repository.app.name
  enabled    = true
}

resource "github_repository_dependabot_security_updates" "app" {
  repository = data.github_repository.app.name
  enabled    = false

  depends_on = [github_repository_vulnerability_alerts.app]
}

# ---------------------------------------------------------------------------
# 5. Repository-Variablen (nicht geheim)
# ---------------------------------------------------------------------------
resource "github_actions_variable" "app" {
  for_each = var.actions_variables

  repository    = data.github_repository.app.name
  variable_name = each.key
  value         = each.value
}
