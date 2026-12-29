variable "hub" {
  type = object({
    git_ref   = string
    bbd_draft = bool
  })
  description = "Hub module coordinates."
}

variable "ionos_username" {
  type        = string
  description = "Username of an administrator of contract 32373825, with two-factor authentication off."
}

variable "ionos_password" {
  type        = string
  sensitive   = true
  description = "Password of `ionos_username`."
}
