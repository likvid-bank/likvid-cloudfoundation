# Hub building-block coordinates — single source of truth for the deployment (main.tf, via terragrunt
# input) and a future e2e smoke test.
locals {
  module = "stackit/server"

  # A commit on main: a PR head stops resolving once its branch is squash-merged and deleted.
  git_ref = "e5f7a7302e535eec7203e2fb76c09909d64e3201"

  bbd_draft = false
}
