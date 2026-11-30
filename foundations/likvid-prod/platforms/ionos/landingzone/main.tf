module "this" {
  source = "github.com/meshcloud/meshstack-hub//modules/ionos/datacenter?ref=${var.hub.git_ref}"

  meshstack = {
    owning_workspace_identifier = meshstack_workspace.this.metadata.name
    platform_identifier         = "likvid-ionos"
  }

  hub = {
    git_ref   = var.hub.git_ref
    bbd_draft = var.hub.bbd_draft
  }

  # The type the existing platform `meshcloud-ionos-dev.sovereign` already uses.
  ionos_platform_type        = "IONOS"
  ionos_platform_type_create = false

  # Never delete this user: IONOS keeps a deleted user's email reserved.
  ionos_service_user_email = "likvid-ionos-platform@meshcloud.io"
}

resource "meshstack_workspace" "this" {
  metadata = {
    name = "ionos-platform"
    tags = {
      SecurityContact = ["cloudfoundation@likvid.io"]
      BusinessUnit    = ["IT"]

      # The policy `Workspace-Project` intersects this with `meshProject.environment`, so a project
      # can only exist in an environment its workspace also carries. Unset, the intersection is empty
      # and every project creation in this workspace fails with a 403.
      environment = ["dev", "qa", "test", "prod"]
    }
  }

  spec = {
    display_name                    = "IONOS Cloud Platform"
    platform_builder_access_enabled = true
  }

  lifecycle {
    prevent_destroy = true
  }
}
