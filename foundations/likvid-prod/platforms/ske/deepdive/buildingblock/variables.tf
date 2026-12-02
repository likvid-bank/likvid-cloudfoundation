variable "workspace_identifier" {
  type = string
}

variable "project_identifier" {
  type = string
}

variable "landing_zone" {
  type        = string
  description = "Selects the quota of the namespace."
}

variable "users" {
  type = list(object({
    meshIdentifier = string
    username       = string
    firstName      = string
    lastName       = string
    email          = string
    euid           = string
    roles          = list(string)
  }))
}

variable "quotas" {
  type        = map(map(string))
  description = "ResourceQuota hard limits per landing zone identifier."
}

variable "ske_project_id" {
  type = string
}

variable "ske_cluster_name" {
  type = string
}

variable "tenant_uuid" {
  type        = string
  description = "The tenant this block sets up. The Postgres DB block is ordered on it."
}

variable "postgres_definition_version_ref" {
  type = object({
    uuid = string
  })
  description = "Version of the Postgres DB definition that every namespace gets."
}
