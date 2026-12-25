variable "github_owner" {
  description = "GitHub-User oder Organisation, dem das Repo gehoert"
  type        = string
  default     = "lustigepepe"
}

variable "repository" {
  description = "Name des App-Repos"
  type        = string
  default     = "home_kind_app"
}

variable "prod_reviewers" {
  description = "GitHub-Usernamen, die den Prod-Deploy freigeben duerfen (max. 6)"
  type        = list(string)
  default     = ["lustigepepe"]
}

variable "required_checks" {
  description = <<-EOT
    Status-Checks, die vor dem Merge nach main gruen sein muessen.
    Die Namen muessen exakt so lauten, wie sie im Pull Request erscheinen
    (bei GitHub Actions ist das der Job-Name bzw. "name:" des Jobs).
  EOT
  type        = list(string)
  default = [
    "lint",
    "format",
    "trivy-deps",
    "checkov",
    "unit-tests",
    "Codacy Static Code Analysis",
  ]
}

variable "allow_admin_bypass" {
  description = "true = Admins duerfen das Ruleset umgehen (direkter Push auf main ohne Checks)"
  type        = bool
  default     = true
}

variable "allowed_action_patterns" {
  description = "Actions von Drittanbietern, die zusaetzlich zu GitHub-eigenen und verifizierten Actions erlaubt sind"
  type        = list(string)
  default = [
    "aquasecurity/*",
    "bridgecrewio/*",
    "zaproxy/*",
    "grafana/*",
    "azure/*",
    "docker/*",
  ]
}

variable "actions_variables" {
  description = "Nicht geheime Repository-Variablen fuer den Workflow (vars.NAME)"
  type        = map(string)
  default     = {}
}
