output "namespace" {
  value = kubernetes_namespace_v1.this.metadata[0].name
}

output "summary" {
  value = <<-EOT
  # Namespace `${kubernetes_namespace_v1.this.metadata[0].name}`

  Landing zone `${var.landing_zone}` gives this namespace the quota below.

  | Resource | Limit |
  |---|---|
  %{for key, value in var.quotas[var.landing_zone]~}
  | `${key}` | ${value} |
  %{endfor~}

  The building block Postgres DB writes the Secret `postgres` with the database login into it.
  EOT
}
