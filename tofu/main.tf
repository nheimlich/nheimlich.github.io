terraform {
  backend "local" {
    path = "./.ic_state/website/terraform.tfstate"
  }

  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }
}

provider "github" {}

provider "cloudflare" {}

locals {
  cf_account_id = "dfe0ebe64d7d3b700579c1c22ea3c4b6"
  cf_zone_id    = "b275906925f5101a9af8483237748358"
  cf_project    = "nhlabs-org"
}

resource "github_repository" "website" {
  name                        = "nheimlich.github.io"
  description                 = "Personal Website"
  visibility                  = "public"
  allow_merge_commit          = false
  allow_rebase_merge          = false
  allow_update_branch         = false
  allow_squash_merge          = true
  delete_branch_on_merge      = true
  has_issues                  = false
  has_projects                = false
  has_wiki                    = false
  homepage_url                = "https://nhlabs.org"
  web_commit_signoff_required = true
  squash_merge_commit_title   = "COMMIT_OR_PR_TITLE"
  squash_merge_commit_message = "COMMIT_MESSAGES"

  security_and_analysis {
    secret_scanning {
      status = "enabled"
    }
    secret_scanning_push_protection {
      status = "enabled"
    }
  }
}

resource "github_repository_ruleset" "website_main_protection" {
  name        = "website-protection"
  repository  = github_repository.website.name
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/heads/main"]
      exclude = []
    }
  }

  bypass_actors {
    actor_id    = 5
    actor_type  = "RepositoryRole"
    bypass_mode = "always"
  }

  rules {
    deletion                = true
    non_fast_forward        = true
    required_linear_history = true
    required_signatures     = true
  }
}

resource "cloudflare_pages_project" "site" {
  account_id        = local.cf_account_id
  name              = local.cf_project
  production_branch = "main"

  build_config = {
    build_command   = ""
    destination_dir = "src"
    root_dir        = ""
  }

  source = {
    type = "github"
    config = {
      owner                          = "nheimlich"
      repo_name                      = "nheimlich.github.io"
      production_branch              = "main"
      production_deployments_enabled = true
      pr_comments_enabled            = false
    }
  }
}

resource "cloudflare_pages_domain" "site" {
  account_id   = local.cf_account_id
  project_name = cloudflare_pages_project.site.name
  name         = "nhlabs.org"
}

resource "cloudflare_pages_domain" "www" {
  account_id   = local.cf_account_id
  project_name = cloudflare_pages_project.site.name
  name         = "www.nhlabs.org"
}

resource "cloudflare_email_routing_address" "nolan" {
  account_id = local.cf_account_id
  email      = "nolan.heimlich@gmail.com"
}

resource "cloudflare_email_routing_rule" "nolan" {
  zone_id = local.cf_zone_id
  name    = "nolan@nhlabs.org"
  enabled = true

  matchers = [{
    type  = "literal"
    field = "to"
    value = "nolan@nhlabs.org"
  }]

  actions = [{
    type  = "forward"
    value = [cloudflare_email_routing_address.nolan.email]
  }]
}

resource "cloudflare_dns_record" "dev" {
  zone_id = local.cf_zone_id
  name    = "dev.nhlabs.org"
  type    = "A"
  content = "192.168.64.2"
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "dev_wildcard" {
  zone_id = local.cf_zone_id
  name    = "*.dev.nhlabs.org"
  type    = "A"
  content = "192.168.64.2"
  ttl     = 1
  proxied = false
}
