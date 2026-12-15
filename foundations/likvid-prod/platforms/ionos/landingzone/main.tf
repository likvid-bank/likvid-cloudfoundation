module "this" {
  source = "github.com/meshcloud/meshstack-hub//modules/ionos/datacenter?ref=${var.hub.git_ref}"

  meshstack = {
    owning_workspace_identifier = meshstack_workspace.this.metadata.name
    platform_identifier         = "likvid-ionos"

    # The same as on the OTC and STACKIT landing zones. The policy "Enforce Landing Zone Family
    # clearance" intersects `LandingZoneFamily` with a project's `LandingZoneClearance`, and both are
    # single-select, so the two must be equal.
    tags = {
      landingzone = {
        LandingZoneFamily = ["cloud-native"]
        environment       = ["dev", "qa", "test", "prod"]
        confidentiality   = ["internal", "public"]
      }
      building_block = {
        LandingZoneClearance = ["cloud-native"]
      }
    }
  }

  hub = {
    git_ref   = var.hub.git_ref
    bbd_draft = var.hub.bbd_draft
  }

  # The type the existing platform `meshcloud-ionos-dev.sovereign` already uses.
  ionos_platform_type        = "IONOS"
  ionos_platform_type_create = false

  # Contract 32373825 also holds the datacenters of other meshStack instances.
  ionos_datacenter_name_prefix = "likvid"

  # A token of an administrator of contract 32373825; see ../README.md for renewing it.
  ionos_token = var.ionos_token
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
