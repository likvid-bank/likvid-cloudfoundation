# One tenant per landing zone, so applying this unit runs the compartment building block in each of
# them. Long-lived, to give smoke tests of later service building blocks a tenant to order on.
# The landing zones come from meshstack_building_block.this, so a first apply needs
# `-target=meshstack_building_block.this` before the rest.

data "meshstack_landingzone" "this" {
  for_each = toset(["cloud-native", "sandbox"])

  metadata = {
    name = "likvid-oci-${each.key}"
  }
}

resource "meshstack_project" "e2e" {
  for_each = data.meshstack_landingzone.this

  metadata = {
    name               = "likvid-oci-e2e-${each.key}"
    owned_by_workspace = meshstack_workspace.this.metadata.name
  }

  spec = {
    display_name = "OCI Smoke Tests (${each.value.spec.display_name})"

    # The instance requires `LandingZoneClearance`, `Schutzbedarf` and `projectOwner`; `environment`
    # picks the compartment below the Cloud-Native one.
    tags = {
      LandingZoneClearance = ["cloud-native"]
      Schutzbedarf         = ["internal"]
      environment          = ["dev"]
      ResponsibilityLevel  = ["Cloud Pro"]
      # The API key that applies this unit, as the OTC landing zone names it on its projects.
      projectOwner = ["cloudfoundation-deploy (cloud-foundation)"]
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "meshstack_tenant" "e2e" {
  # Over the landing zones, because for_each over the projects warns about their payment method
  # attributes.
  for_each = data.meshstack_landingzone.this

  wait_for_completion = true

  metadata = {
    owned_by_workspace = meshstack_project.e2e[each.key].metadata.owned_by_workspace
    owned_by_project   = meshstack_project.e2e[each.key].metadata.name
  }

  spec = {
    platform_ref     = each.value.spec.platform_ref
    landing_zone_ref = each.value.ref
  }

  lifecycle {
    prevent_destroy = true
  }
}

output "e2e_tenant_uuids" {
  description = "For smoke tests, which read no state."
  value       = { for k, t in meshstack_tenant.e2e : k => t.metadata.uuid }
}
