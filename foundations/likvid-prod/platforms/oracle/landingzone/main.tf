module "this" {
  source = "github.com/meshcloud/meshstack-hub//reference-architectures/oci-landingzone?ref=${var.hub.git_ref}"

  meshstack = {
    owning_workspace_identifier = meshstack_workspace.this.metadata.name

    # The provider's default-runner lookup answers 403 to the cloudfoundation key, and could pick
    # either of the instance's two runners. This is the one the definition already runs on.
    runner_ref = { kind = "meshBuildingBlockRunner", uuid = "98520496-627d-43e6-82da-ce499179ff3f" }
  }

  hub = {
    git_ref   = var.hub.git_ref
    bbd_draft = var.hub.bbd_draft
  }

  # Gates on the definition itself, switched on in meshPanel. The provider asserts its own defaults
  # whenever a definition sets no policies, so leaving these out turns them off on the next apply.
  approval_policies = {
    manual_triggers = true
    version_upgrade = true
  }
}

resource "meshstack_building_block" "this" {
  spec = {
    building_block_definition_version_ref = module.this.building_block_definition.version_ref

    display_name = "OCI Landing Zone"
    target_ref   = meshstack_workspace.this.ref

    approval_policies = {
      any_input_changes  = true
      manual_triggers    = true
      user_input_changes = true
      version_upgrade    = true
    }

    inputs = {
      platform_identifier = { value = jsonencode("likvid-oci") }

      # The type the panel-built `oracle-oci` platform registered, which meshPanel cannot delete.
      platform_type        = { value = jsonencode("ORACLE-OCI") }
      platform_type_create = { value = jsonencode(false) }

      # Without this the architecture creates its own meshLocation and the platform becomes
      # `likvid-oci.likvid-oci` instead of `likvid-oci.global`.
      use_global_location = { value = jsonencode(true) }

      oci_tenancy_ocid = { value = jsonencode("ocid1.tenancy.oc1..aaaaaaaaej7epkdwsl5rjnneas42fhgwudbfrovotuud5gflsqrlis5wdw2a") }
      oci_region       = { value = jsonencode("eu-frankfurt-1") }
      oci_user_ocid    = { value = jsonencode(var.oci_user_ocid) }
      oci_fingerprint  = { value = jsonencode(var.oci_fingerprint) }

      # The foundation compartment the panel-built platform used too, which keeps everything
      # meshStack creates out of the rest of the tenancy.
      root_compartment_id = { value = jsonencode("ocid1.compartment.oc1..aaaaaaaa2yincyn6x4tusxfluj34uudupphdlpweahpof3jbjwwtaoudkhqq") }
      backplane_email     = { value = jsonencode("cloudfoundation+likvid-oci@likvid.io") }

      environments        = { value = jsonencode(["dev", "qa", "test", "prod"]) }
      environment_tag_key = { value = jsonencode("environment") }

      audit_retention_days = { value = jsonencode(365) }

      # Enterprise application "OCI Cloud SSO" in the meshcloud Entra ID tenant, set up by hand like
      # the one of the T Cloud Public landing zone. It sends the email as NameID.
      identity_provider = { value = jsonencode(jsonencode({
        name              = "Azure AD SSO"
        saml_metadata_url = "https://login.microsoftonline.com/5f0e994b-6436-4f58-be96-4dc7bebff827/federationmetadata/2007-06/federationmetadata.xml?appid=0e0776b2-f594-49cd-896f-d75b12b99256"
      })) }

      tags = { value = jsonencode(jsonencode({
        # The policy "Enforce Landing Zone Family clearance" intersects `LandingZoneFamily` with a
        # project's `LandingZoneClearance`, and both are single-select, so the two must be equal.
        landingzone = [
          { key = "LandingZoneFamily", values = ["cloud-native"] },
          { key = "environment", values = ["dev", "qa", "test", "prod"] },
          { key = "confidentiality", values = ["internal", "public"] },
        ]

        building_block = [
          { key = "LandingZoneClearance", values = ["cloud-native"] },
        ]
      })) }

      oci_private_key = { sensitive = {
        secret_value   = var.oci_private_key
        secret_version = nonsensitive(sha256(var.oci_private_key))
      } }
    }
  }

  # The definition is `deletion_mode = "DELETE"`, so destroying this block tears down the platform
  # and the compartment layout.
  lifecycle {
    prevent_destroy = true

    postcondition {
      condition     = self.status.succeeded
      error_message = "Building block ${self.metadata.uuid} did not succeed (health status ${self.status.health_status}, action ${self.status.action}). See its run in meshPanel."
    }
  }
}

resource "meshstack_workspace" "this" {
  metadata = {
    name = "oci-platform"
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
    display_name                    = "Oracle Cloud Platform"
    platform_builder_access_enabled = true
  }

  lifecycle {
    prevent_destroy = true
  }
}
