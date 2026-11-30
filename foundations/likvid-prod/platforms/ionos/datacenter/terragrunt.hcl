include "common" {
  path = find_in_parent_folders("common.hcl")
}

include "platform" {
  path = find_in_parent_folders("platform.hcl")
}

# Needs IONOS_USERNAME and IONOS_PASSWORD of a contract administrator of contract 34858204, which are
# not GitHub secrets: skip from CI and run manually.
exclude {
  if      = true
  actions = ["plan", "test"]
}

# Registers the platform, its landing zone and the datacenter building block definition, and creates
# the backplane user the definition runs as.
terraform {
  source = "git::https://github.com/meshcloud/meshstack-hub.git//modules/ionos/datacenter?ref=c482a5749df6da28796abef85d0be1aa825e09ef"
}

inputs = {
  hub = {
    git_ref   = "c482a5749df6da28796abef85d0be1aa825e09ef"
    bbd_draft = true
  }

  meshstack = {
    owning_workspace_identifier = "likvid-cloud"
    platform_identifier         = "likvid-ionos"
  }

  # The type the existing platform `meshcloud-ionos-dev.sovereign` already uses.
  ionos_platform_type        = "IONOS"
  ionos_platform_type_create = false

  # Never delete this user: IONOS keeps a deleted user's email reserved.
  ionos_service_user_email = "likvid-meshstack-bb@meshcloud.io"
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite"
  contents  = <<EOF
provider "meshstack" {
  endpoint  = "https://federation.demo.meshcloud.io"
  workspace = "likvid-cloud"
}

provider "ionoscloud" {}
EOF
}
