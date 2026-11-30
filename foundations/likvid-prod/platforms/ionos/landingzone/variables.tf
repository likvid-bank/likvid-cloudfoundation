variable "hub" {
  type = object({
    git_ref   = string
    bbd_draft = bool
  })
  description = "Hub module coordinates."
}

variable "ionos_token" {
  type        = string
  sensitive   = true
  description = "IONOS Cloud API token of a contract administrator."
}
