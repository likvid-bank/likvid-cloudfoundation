terraform {
  required_version = ">= 1.0"

  required_providers {
    meshstack = {
      source  = "meshcloud/meshstack"
      version = ">= 0.29.1"
    }
  }
}

provider "meshstack" {
  profile   = "likvid-bank-demo"
  workspace = local.owning_workspace_identifier
}
