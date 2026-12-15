# Hub building-block coordinates — single source of truth for both the
# deployment (main.tf, via terragrunt input) and the e2e smoke test.
locals {
  module    = "stackit/storage-bucket"
  git_ref   = "e5f7a7302e535eec7203e2fb76c09909d64e3201"
  bbd_draft = true
}
