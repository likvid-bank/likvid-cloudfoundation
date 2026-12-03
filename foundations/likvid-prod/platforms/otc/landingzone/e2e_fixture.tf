# The tenant the smoke tests in ../e2e order their building blocks on. It is long-lived because
# T Cloud Public cannot delete a project: a tenant per run would leave one behind every night.
# Creating it runs the landing zone's project building block once, which is that one's only test.

data "meshstack_landingzone" "default" {
  metadata = {
    name = "likvid-otc-default"
  }
}

resource "meshstack_project" "e2e" {
  metadata = {
    name               = "likvid-otc-e2e-dev"
    owned_by_workspace = meshstack_workspace.this.metadata.name
  }

  spec = {
    display_name = "T Cloud Public Smoke Tests"

    # The landing zone's own management project carries the same; the instance requires
    # `LandingZoneClearance`, `Schutzbedarf` and `projectOwner`.
    tags = {
      LandingZoneClearance = ["cloud-native"]
      Schutzbedarf         = ["internal"]
      environment          = ["dev"]
      ResponsibilityLevel  = ["Cloud Pro"]
      # The API key that applies this unit, as the landing zone names it on its management project.
      projectOwner = ["cloudfoundation-deploy (cloud-foundation)"]
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "meshstack_tenant" "e2e" {
  # The smoke tests need the T Cloud Public project to exist, so the apply waits for it.
  wait_for_completion = true

  metadata = {
    owned_by_workspace = meshstack_project.e2e.metadata.owned_by_workspace
    owned_by_project   = meshstack_project.e2e.metadata.name
  }

  spec = {
    platform_ref     = data.meshstack_landingzone.default.spec.platform_ref
    landing_zone_ref = data.meshstack_landingzone.default.ref
  }

  lifecycle {
    prevent_destroy = true
  }
}

output "e2e_tenant_uuid" {
  description = "Spelled out in ../e2e/fixtures.hcl, which reads no state."
  value       = meshstack_tenant.e2e.metadata.uuid
}
