# Foundation-mode smoke tests of the building blocks the OCI landing zone publishes — see the `hub`
# skill for the protocol. Each unit is named after the hub module it tests.

locals {
  hub       = read_terragrunt_config("${get_parent_terragrunt_dir()}/../hub.hcl")
  smoke_run = read_terragrunt_config(find_in_parent_folders("smoke_run.hcl"))

  module = basename(get_terragrunt_dir())
}

terraform {
  source = "git::https://github.com/meshcloud/meshstack-hub.git//modules/oci/${local.module}/e2e?ref=${local.hub.locals.git_ref}"
}

generate "smoke_tfvars" {
  path              = "smoke.auto.tfvars.json"
  if_exists         = "overwrite"
  disable_signature = true
  contents = jsonencode({
    test_context = {
      mode = "foundation"
      # The landing zone publishes its definitions in oci-platform, and its platform only there.
      workspace = "oci-platform"
      bbd_draft = local.hub.locals.bbd_draft
      run_id    = local.smoke_run.locals.run_id
      meshstack = {
        project_identifier_suffix = ""
        tag_schema = {
          mandatory = {
            # The tags this instance requires on a project, as ../landingzone/e2e_fixture.tf sets them.
            project = {
              LandingZoneClearance = ["cloud-native"]
              Schutzbedarf         = ["internal"]
              environment          = ["dev"]
              ResponsibilityLevel  = ["Cloud Pro"]
              projectOwner         = ["cloudfoundation-deploy (cloud-foundation)"]
            }
            payment_method = {}
          }
        }
      }
      fixtures = {
        oci = {
          # Spelled out, because a smoke test reads no deployment state: platform `likvid-oci` and
          # the landing zone ../landingzone creates, with the prefix it passes the definition.
          platform_uuid           = "b9121953-6c9b-4dd3-97f2-36897c9ad22b"
          landing_zone_name       = "likvid-oci-sandbox"
          compartment_name_prefix = "likvid-oci"
        }
      }
    }
  })
}
