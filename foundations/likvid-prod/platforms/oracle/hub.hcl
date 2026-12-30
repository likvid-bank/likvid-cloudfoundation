# Read by the landing zone, so a new hub ref moves it.
locals {
  # A commit on main: a branch stops resolving once it is squash-merged and deleted.
  # meshcloud/meshstack-hub#555.
  git_ref   = "7158d5b91c229fd3fe83dda4c356cc4173c8ce2c"
  bbd_draft = true
}
