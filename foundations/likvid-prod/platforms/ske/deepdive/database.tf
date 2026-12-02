locals {
  shared_instance_ids = {
    dev  = "c9b57beb-f726-42cd-8c3a-1047b3ca96d4"
    prod = "b5f0614d-6cff-4682-9778-0deab031d2e0"
  }
}

# The Postgres DB code from main, offered on this platform's landing zones under its own name, so the
# public demo's agent still builds "Postgres DB" from scratch.
resource "meshstack_building_block_definition" "database" {
  metadata = {
    owned_by_workspace = local.owning_workspace_identifier
  }

  spec = {
    display_name     = "Team Database (DeepDive)"
    description      = "A PostgreSQL database for your namespace on the platform's shared instance, with the credentials delivered as the Kubernetes Secret postgres."
    target_type      = "TENANT_LEVEL"
    run_transparency = true

    supported_platforms = [
      for lz in meshstack_landingzone.this : { kind = lz.ref.kind, name = lz.ref.name, uuid = null }
    ]
  }

  version_spec = {
    draft         = true
    deletion_mode = "DELETE"
    runner_ref    = { kind = "meshBuildingBlockRunner", uuid = local.runner_uuid }

    implementation = {
      terraform = {
        terraform_version              = "1.12.5"
        repository_url                 = "https://github.com/likvid-bank/likvid-cloudfoundation.git"
        repository_path                = "foundations/likvid-prod/platforms/ske/postgres/buildingblock"
        ref_name                       = "d3b3415e4028d08a862d5f21fe1516ef0f26fc99"
        use_mesh_http_backend_fallback = true
      }
    }

    inputs = {
      workspace_identifier = {
        display_name    = "Workspace"
        type            = "STRING"
        assignment_type = "WORKSPACE_IDENTIFIER"
      }

      project_identifier = {
        display_name    = "Project"
        type            = "STRING"
        assignment_type = "PROJECT_IDENTIFIER"
      }

      namespace = {
        display_name    = "Namespace"
        type            = "STRING"
        assignment_type = "PLATFORM_TENANT_ID"
      }

      landing_zone_identifier = {
        display_name    = "Landing Zone"
        type            = "STRING"
        assignment_type = "LANDING_ZONE_IDENTIFIER"
      }

      instance_ids = {
        display_name    = "Shared Instances"
        type            = "CODE"
        assignment_type = "STATIC"
        argument = jsonencode(jsonencode({
          for key, lz in meshstack_landingzone.this : lz.metadata.name => local.shared_instance_ids[key]
        }))
      }

      stackit_project_id = {
        display_name    = "STACKIT Project ID"
        type            = "STRING"
        assignment_type = "STATIC"
        argument        = jsonencode("e6b5a5ef-6207-4eb2-94b8-be843e057999")
      }

      job_namespace = {
        display_name    = "Job Namespace"
        type            = "STRING"
        assignment_type = "STATIC"
        argument        = jsonencode("devops-platform-shared-postgres")
      }

      ske_project_id = {
        display_name    = "SKE Project ID"
        type            = "STRING"
        assignment_type = "STATIC"
        argument        = jsonencode(local.ske_project_id)
      }

      ske_cluster_name = {
        display_name    = "SKE Cluster Name"
        type            = "STRING"
        assignment_type = "STATIC"
        argument        = jsonencode(local.ske_cluster_name)
      }

      STACKIT_SERVICE_ACCOUNT_EMAIL = {
        display_name    = "STACKIT Service Account Email"
        type            = "STRING"
        assignment_type = "STATIC"
        is_environment  = true
        argument        = jsonencode(local.service_account_email)
      }

      STACKIT_USE_OIDC = {
        display_name    = "STACKIT Use OIDC"
        type            = "STRING"
        assignment_type = "STATIC"
        is_environment  = true
        argument        = jsonencode("1")
      }

      STACKIT_FEDERATED_TOKEN_FILE = {
        display_name    = "STACKIT Federated Token File"
        type            = "STRING"
        assignment_type = "STATIC"
        is_environment  = true
        argument        = jsonencode("/var/run/secrets/workload-identity/azure/token")
      }
    }

    outputs = {
      database = {
        display_name    = "Database"
        type            = "STRING"
        assignment_type = "NONE"
      }
      username = {
        display_name    = "Username"
        type            = "STRING"
        assignment_type = "NONE"
      }
      host = {
        display_name    = "Host"
        type            = "STRING"
        assignment_type = "NONE"
      }
      port = {
        display_name    = "Port"
        type            = "INTEGER"
        assignment_type = "NONE"
      }
      secret_name = {
        display_name    = "Kubernetes Secret"
        type            = "STRING"
        assignment_type = "NONE"
      }
      summary = {
        display_name    = "Summary"
        type            = "STRING"
        assignment_type = "SUMMARY"
      }
    }
  }
}
