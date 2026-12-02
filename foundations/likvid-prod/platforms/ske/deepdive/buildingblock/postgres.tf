# The run's API key orders the child. On a new tenant it waits for the namespace, which meshStack
# sets as the Platform Tenant ID only after this run succeeds.
resource "meshstack_building_block" "postgres" {
  depends_on = [kubernetes_namespace_v1.this]

  lifecycle {
    # On a new tenant the child shows PROVIDE_INPUT until this run succeeds and sets the namespace.
    postcondition {
      condition     = self.status.succeeded || contains(["PROVIDE_INPUT", "WAITING_FOR_DEPENDENCY", "PENDING", "IN_PROGRESS"], self.status.action)
      error_message = "Building block ${self.metadata.uuid} did not succeed (health status ${self.status.health_status}, action ${self.status.action}). See its run in meshPanel."
    }
  }

  spec = {
    building_block_definition_version_ref = var.postgres_definition_version_ref
    display_name                          = "Postgres DB"
    target_ref                            = { kind = "meshTenant", uuid = var.tenant_uuid }
    inputs                                = {}
  }
}
