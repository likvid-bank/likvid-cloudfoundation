locals {
  namespace = "${var.workspace_identifier}-${var.project_identifier}"

  cluster_roles = {
    admin  = "admin"
    user   = "edit"
    reader = "view"
  }

  # A RoleBinding needs at least one subject, so a role without members gets none.
  role_members = {
    for role, cluster_role in local.cluster_roles : role => [for user in var.users : user.email if contains(user.roles, role)]
  }
}

resource "kubernetes_namespace_v1" "this" {
  metadata {
    name = local.namespace
    labels = {
      "meshcloud.io/workspace"    = var.workspace_identifier
      "meshcloud.io/project"      = var.project_identifier
      "meshcloud.io/landing-zone" = var.landing_zone
    }
  }
}

resource "kubernetes_resource_quota_v1" "this" {
  metadata {
    name      = "quota"
    namespace = kubernetes_namespace_v1.this.metadata[0].name
  }

  spec {
    hard = var.quotas[var.landing_zone]
  }
}

resource "kubernetes_role_binding_v1" "this" {
  for_each = { for role, members in local.role_members : role => members if length(members) > 0 }

  metadata {
    name      = local.cluster_roles[each.key]
    namespace = kubernetes_namespace_v1.this.metadata[0].name
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = local.cluster_roles[each.key]
  }

  dynamic "subject" {
    for_each = each.value

    content {
      api_group = "rbac.authorization.k8s.io"
      kind      = "User"
      name      = subject.value
    }
  }
}
