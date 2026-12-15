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

# Needs IONOS_TOKEN of a contract administrator of contract 32373825 (MESHCLOUD-DEMO), which is no GitHub secret: skip
# from CI and run manually.
exclude {
  if      = true
  actions = ["plan", "test"]
}

inputs = {
  hub = {
    git_ref   = "61ef3d287fbe585757d572615607b61fb09740d6"
    bbd_draft = true
  }

  ionos_token = get_env("IONOS_TOKEN")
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

provider "ionoscloud" {}
EOT
}
