terraform {
  required_version = ">= 1.6"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.13"
    }
  }
}

# Token kommt aus der Umgebungsvariable GITHUB_TOKEN (Admin-Rechte auf das Repo).
provider "github" {
  owner = var.github_owner
}
