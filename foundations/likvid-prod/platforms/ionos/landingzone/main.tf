module "this" {
  source = "github.com/meshcloud/meshstack-hub//reference-architectures/ionos-landingzone?ref=${var.hub.git_ref}"

  meshstack = {
    owning_workspace_identifier = meshstack_workspace.this.metadata.name
  }

  hub = {
    git_ref   = var.hub.git_ref
    bbd_draft = var.hub.bbd_draft
  }

  # The provider asserts its own defaults whenever a definition sets no policies, so leaving these out
  # turns them off on the next apply.
  approval_policies = {
    any_input_changes  = true
    manual_triggers    = true
    user_input_changes = true
    version_upgrade    = true
  }
}

resource "meshstack_building_block" "this" {
  spec = {
    building_block_definition_version_ref = module.this.building_block_definition.version_ref

    display_name = "IONOS Cloud Landing Zone"
    target_ref   = meshstack_workspace.this.ref

    inputs = {
      # Not `likvid-ionos`: meshStack never deletes a platform, and the former one keeps that identifier.
      platform_identifier = { value = jsonencode("likvid-ionos-cloud") }

      # The type of the former `meshcloud-ionos-dev.sovereign`, which meshPanel cannot delete.
      platform_type        = { value = jsonencode("IONOS") }
      platform_type_create = { value = jsonencode(false) }

      # Without this the architecture creates its own meshLocation and the platform becomes
      # `likvid-ionos-cloud.likvid-ionos-cloud` instead of `likvid-ionos-cloud.global`.
      use_global_location = { value = jsonencode(true) }

      # Contract 32373825 (MESHCLOUD-DEMO). It also holds the datacenters of other meshStack
      # instances, so ours carry the prefix `likvid`.
      ionos_username         = { value = jsonencode(var.ionos_username) }
      ionos_location         = { value = jsonencode("de/fra") }
      datacenter_name_prefix = { value = jsonencode("likvid") }

      ionos_password = { sensitive = {
        secret_value   = var.ionos_password
        secret_version = nonsensitive(sha256(var.ionos_password))
      } }

      ionos_user_force_sec_auth = { value = jsonencode(true) }

      # Every service the architecture offers; the labels are its own.
      services = { value = jsonencode([
        "Server: VM with SSH access",
        "Storage Bucket: S3 object storage for the project's members",
        "PostgreSQL: managed database in the datacenter's network",
        "Kubernetes: managed cluster with a node pool in the datacenter",
        "Container Registry: private image registry",
      ]) }

      tags = { value = jsonencode(jsonencode({
        # The same as on the OTC and STACKIT landing zones. The policy "Enforce Landing Zone Family
        # clearance" intersects `LandingZoneFamily` with a project's `LandingZoneClearance`, and both
        # are single-select, so the two must be equal.
        landingzone = [
          { key = "LandingZoneFamily", values = ["cloud-native"] },
          { key = "environment", values = ["dev", "qa", "test", "prod"] },
          { key = "confidentiality", values = ["internal", "public"] },
        ]
        building_block = [
          { key = "LandingZoneClearance", values = ["cloud-native"] },
        ]
      })) }
    }
  }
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
