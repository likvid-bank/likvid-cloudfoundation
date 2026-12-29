variable "hub" {
  type = object({
    git_ref   = string
    bbd_draft = bool
  })
  description = "Hub reference-architecture coordinates."
}

variable "oci_user_ocid" {
  type        = string
  description = "OCID of a tenancy administrator, which the architecture deploys with."
}

variable "oci_fingerprint" {
  type        = string
  description = "Fingerprint of the API key of `oci_user_ocid`."
}

variable "oci_private_key" {
  type        = string
  sensitive   = true
  description = "PEM private key of the API key of `oci_user_ocid`."
}
