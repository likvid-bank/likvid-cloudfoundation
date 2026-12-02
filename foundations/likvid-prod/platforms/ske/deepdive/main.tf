locals {
  owning_workspace_identifier = "devops-platform"
  runner_uuid                 = "98520496-627d-43e6-82da-ce499179ff3f"
  service_account_email       = "ske-namespace-kt6i2pi8@sa.stackit.cloud"
  ske_project_id              = "47787660-94b9-4fb6-8bf7-53a90c41b26a"
  ske_cluster_name            = "starterkit"

  # Draft version 2 of "Postgres DB", the first that supports the deep-dive landing zones.
  postgres_definition_version_uuid = "6ba98a62-271c-4332-b624-3947c5a461a6"

  # The building block code, pinned so that every code change becomes a new version.
  building_block_commit = "96551e4a202a87d9c146b035623ff4a4860ea8e4"

  landing_zones = {
    dev = {
      display_name = "SKE DeepDive Dev"
      quota = {
        "requests.cpu"           = "250m"
        "requests.memory"        = "256Mi"
        "limits.cpu"             = "500m"
        "limits.memory"          = "512Mi"
        "persistentvolumeclaims" = "2"
        "requests.storage"       = "1Gi"
      }
    }
    prod = {
      display_name = "SKE DeepDive Prod"
      quota = {
        "requests.cpu"           = "500m"
        "requests.memory"        = "512Mi"
        "limits.cpu"             = "1"
        "limits.memory"          = "1Gi"
        "persistentvolumeclaims" = "4"
        "requests.storage"       = "2Gi"
      }
    }
  }
}

resource "meshstack_platform" "this" {
  metadata = {
    name               = "ske-deep-dive"
    owned_by_workspace = local.owning_workspace_identifier
  }

  spec = {
    display_name = "SKE DeepDive"
    description  = "A namespace on the SKE cluster, created by the setup building block SKE Platform DeepDive."
    endpoint     = "https://api.starterkit.9e0d93f4f2.s.ske.eu01.onstackit.cloud"

    location_ref = {
      name = "sovereign"
    }

    availability = {
      restriction              = "PRIVATE"
      publication_state        = "UNPUBLISHED"
      restricted_to_workspaces = [local.owning_workspace_identifier]
      hidden_in_marketplace    = true
    }

    config = {
      custom = {
        platform_type_ref = { name = "STACKIT" }
        metering = {
          processing = {
            compact_timelines_after_days = 30
            delete_raw_data_after_days   = 65
          }
        }
      }
    }
  }
}

resource "meshstack_landingzone" "this" {
  for_each = local.landing_zones

  metadata = {
    name               = "${meshstack_platform.this.metadata.name}-${each.key}"
    owned_by_workspace = local.owning_workspace_identifier
    tags = {
      environment       = [each.key]
      confidentiality   = ["internal"]
      LandingZoneFamily = ["cloud-native"]
    }
  }

  spec = {
    display_name                  = each.value.display_name
    description                   = "Namespaces with the ${each.key} quota."
    automate_deletion_approval    = true
    automate_deletion_replication = true

    platform_ref = meshstack_platform.this.ref

    platform_properties = {
      custom = {}
    }
  }
}

resource "meshstack_building_block_definition" "this" {
  metadata = {
    owned_by_workspace = local.owning_workspace_identifier
  }

  spec = {
    display_name              = "SKE Platform DeepDive"
    description               = "Creates your project's namespace on the SKE cluster, with the quota of its landing zone and your project members' roles."
    target_type               = "TENANT_LEVEL"
    run_transparency          = true
    use_in_landing_zones_only = false

    supported_platforms = [
      for lz in meshstack_landingzone.this : { kind = lz.ref.kind, name = lz.ref.name, uuid = null }
    ]
  }

  version_spec = {
    draft                      = true
    deletion_mode              = "DELETE"
    only_apply_once_per_tenant = true
    runner_ref                 = { kind = "meshBuildingBlockRunner", uuid = local.runner_uuid }

    implementation = {
      terraform = {
        terraform_version              = "1.12.5"
        repository_url                 = "https://github.com/likvid-bank/likvid-cloudfoundation.git"
        repository_path                = "foundations/likvid-prod/platforms/ske/deepdive/buildingblock"
        ref_name                       = local.building_block_commit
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

      tenant_uuid = {
        display_name    = "Tenant UUID"
        description     = "The tenant this block sets up. The Postgres DB block is ordered on it."
        type            = "STRING"
        assignment_type = "MESHSTACK_TENANT_UUID"
      }

      postgres_definition_version_ref = {
        display_name    = "Postgres DB Version"
        description     = "Version of the Postgres DB definition that every namespace gets."
        type            = "CODE"
        assignment_type = "STATIC"
        argument        = jsonencode(jsonencode({ uuid = local.postgres_definition_version_uuid }))
      }

      landing_zone = {
        display_name    = "Landing Zone"
        description     = "Selects the quota of the namespace."
        type            = "STRING"
        assignment_type = "LANDING_ZONE_IDENTIFIER"
      }

      users = {
        display_name    = "Users"
        description     = "Project members. admin, user and reader get the ClusterRoles admin, edit and view."
        type            = "CODE"
        assignment_type = "USER_PERMISSIONS"
      }

      quotas = {
        display_name    = "Quotas"
        description     = "ResourceQuota hard limits per landing zone."
        type            = "CODE"
        assignment_type = "STATIC"
        argument = jsonencode(jsonencode({
          for key, lz in local.landing_zones : meshstack_landingzone.this[key].metadata.name => lz.quota
        }))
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
      namespace = {
        display_name    = "Namespace"
        type            = "STRING"
        assignment_type = "PLATFORM_TENANT_ID"
      }

      summary = {
        display_name    = "Summary"
        type            = "STRING"
        assignment_type = "SUMMARY"
      }
    }

    # The run orders the Postgres DB block with its API key.
    permissions = [
      "BUILDINGBLOCK_LIST",
      "BUILDINGBLOCK_SAVE",
      "BUILDINGBLOCK_DELETE",
    ]
  }
}

# A separate block, so the stage's "Postgres DB Demo Identity Federation" stays as the demo left it.
resource "meshstack_building_block" "federation" {
  spec = {
    building_block_definition_version_ref = { uuid = "7396b79d-3576-42e2-bd26-781cd3bea76b" }
    display_name                          = "SKE Platform DeepDive Identity Federation"
    target_ref                            = { kind = "meshTenant", uuid = "f781c58b-0b17-4269-9d0a-57f30bc632d6" }
    parent_building_block_refs            = [{ kind = "meshBuildingBlock", uuid = "45a367d5-d443-401d-98e2-f23985204480" }]

    inputs = {
      service_account_email                = { value = jsonencode(local.service_account_email) }
      federated_building_block_definitions = { value = jsonencode(jsonencode([meshstack_building_block_definition.this.metadata.uuid])) }
    }
  }
}
