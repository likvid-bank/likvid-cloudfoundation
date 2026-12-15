# Foundation-mode smoke tests of the service building blocks the landing zone publishes — see the
# `hub` skill for the protocol. Each unit is named after the hub module it tests.

locals {
  hub       = read_terragrunt_config("${get_parent_terragrunt_dir()}/../hub.hcl")
  smoke_run = read_terragrunt_config(find_in_parent_folders("smoke_run.hcl"))

  module = basename(get_terragrunt_dir())

  # Created by ../landingzone/e2e_fixture.tf (output `e2e_tenant_uuid`). Spelled out, because a
  # smoke test reads no deployment state.
  mesh_tenant_id = "07314819-00bb-476e-8dc9-50dd181b48ea"
}

terraform {
  source = "git::https://github.com/meshcloud/meshstack-hub.git//modules/otc/${local.module}/e2e?ref=${local.hub.locals.git_ref}"
}

generate "smoke_tfvars" {
  path              = "smoke.auto.tfvars.json"
  if_exists         = "overwrite"
  disable_signature = true
  contents = jsonencode({
    test_context = {
      mode = "foundation"
      # The landing zone publishes its definitions in otc-platform, and as drafts, which only their
      # owner can order. So the tests order from there too.
      workspace = "otc-platform"
      bbd_draft = local.hub.locals.bbd_draft
      run_id    = local.smoke_run.locals.run_id
      fixtures = {
        otc = { mesh_tenant_id = local.mesh_tenant_id }
      }
    }
  })
}
