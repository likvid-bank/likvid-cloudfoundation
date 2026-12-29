include "common" {
  path = find_in_parent_folders("common.hcl")
}

# requires OCI_USER_OCID, OCI_FINGERPRINT and OCI_PRIVATE_KEY of a tenancy administrator, which are
# no GitHub secrets — skip from CI; run manually with them in the environment
exclude {
  if      = true
  actions = ["plan", "test"]
}

include "platform" {
  path = find_in_parent_folders("platform.hcl")
}

include "hub" {
  path   = "../hub.hcl"
  expose = true
}

inputs = {
  hub = include.hub.locals

  oci_user_ocid   = get_env("OCI_USER_OCID")
  oci_fingerprint = get_env("OCI_FINGERPRINT")
  oci_private_key = get_env("OCI_PRIVATE_KEY")
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite"
  contents  = <<EOF
# The admin workspace, because this unit creates `oci-platform`.
provider "meshstack" {
  endpoint  = "https://federation.demo.meshcloud.io"
  workspace = "likvid-cloud"
}
EOF
}
