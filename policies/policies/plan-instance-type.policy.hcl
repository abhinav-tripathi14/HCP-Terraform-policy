
policy {
  terraform_config {
    required_version = ">= 1.17"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0.0, < 7.0.0"
    }
  }
}
/*
# Module policy - Setup time
module_policy "aws_vpc" "registry_check" {
  enforcement_level = "advisory"

  enforce {
    condition = core::startswith(
      meta.source,
      "app.terraform.io/my-org/"
    )

    error_message = "The VPC module should be sourced from the internal private registry."
  }

  enforce {
    condition = meta.version != null &&
      core::semverconstraint(meta.version, ">= 2.0.0")

    error_message = "The VPC module should be version 2.0.0 or higher."
  }
}*/

# Provider policy - Setup time

provider_policy "aws" "approved_provider" {
  enforcement_level = "mandatory"

  enforce {
    condition = meta.source == "registry.terraform.io/hashicorp/aws"

    error_message = "Only the official HashiCorp AWS provider is permitted."
  }

  enforce {
    condition = meta.version != null && core::semverconstraint(meta.version, ">= 5.0.0, < 7.0.0")

    error_message = "The AWS provider version must be >= 6.0.0 and < 7.0.0."
  }
}


# Resource policy - Plan time
resource_policy "aws_instance" "allowed_instance_type" {
  enforcement_level = "mandatory"

  operations = ["create", "update"]

  enforce {
    condition = attrs.instance_type == "t3.micro"

    error_message = "Only t3.micro instances are allowed."
  }
}
