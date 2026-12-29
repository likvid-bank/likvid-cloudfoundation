include "common" {
  path = find_in_parent_folders("common.hcl")
}

# Not `../platform.hcl`: its legacy units keep their state in AWS S3. This one uses the GCS bucket of
# the OTC and STACKIT platforms.
remote_state {
  backend = "gcs"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite"
  }
  config = {
    skip_bucket_creation = true
    bucket               = "foundation-likvid-prod-tf-states"
    prefix               = "platforms/ionos/landingzone"
  }
}

# Needs IONOS_USERNAME and IONOS_PASSWORD of an administrator of contract 32373825 (MESHCLOUD-DEMO),
# which are no GitHub secrets: skip from CI and run manually.
exclude {
  if      = true
  actions = ["plan", "test"]
}

inputs = {
  hub = {
    git_ref   = "54eaf988c7ab0850325d3e46277078532dfc8b7b"
    bbd_draft = true
  }

  ionos_username = get_env("IONOS_USERNAME")
  ionos_password = get_env("IONOS_PASSWORD")
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite"
  contents  = <<EOT
# The admin workspace, because this unit creates `ionos-platform`.
provider "meshstack" {
  endpoint  = "https://federation.demo.meshcloud.io"
  workspace = "likvid-cloud"
}
EOT
}
