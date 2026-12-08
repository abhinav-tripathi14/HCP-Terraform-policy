
# Provider schema configuration
policy {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.65.0, < 7.0.0"
    }
  }
}

# Configurable enforcement level
input "module_registry_version_check_enforcement_level" {
  type    = string
  default = "advisory"
}

# Governed module definitions
locals {
  governed_modules = [
    {
      name    = "VPC"
      match   = "(?i)vpc"
      source  = "app.terraform.io/test-yashi1/random/random"
      version = "1.0.38"
    }
  ]
}

# Module registry and version validation
module_policy "*" "module_registry_version_check" {

  enforcement_level = input.module_registry_version_check_enforcement_level

  filter = core::length([
    for m in local.governed_modules : m
    if core::regex_match(meta.source, m.match) ||
       core::regex_match(meta.address, m.match)
  ]) > 0

  locals {
    source  = meta.source
    address = meta.address
    version = meta.version

    rule = [
      for m in local.governed_modules : m
      if core::regex_match(local.source, m.match) ||
         core::regex_match(local.address, m.match)
    ][0]
  }

  enforce {
    condition = core::startswith(local.source, local.rule.source)

    error_message = "The ${local.rule.name} module (${local.address}) should be sourced from the approved registry (${local.rule.source}), but uses '${local.source}'."
  }

  enforce {
    condition = local.version != null && core::semverconstraint(local.version, local.rule.version)

    error_message = "The ${local.rule.name} module (${local.address}) version should satisfy '${local.rule.version}' for latest features and security fixes."
  }
}
