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
