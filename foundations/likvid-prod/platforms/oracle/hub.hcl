# Read by the landing zone, so a new hub ref moves it.
locals {
  # The hub branch of the OCI landing zone until it is merged; then a commit on main, since a branch
  # stops resolving once it is squash-merged and deleted.
  git_ref   = "feature/oci-landingzone"
  bbd_draft = true
}
