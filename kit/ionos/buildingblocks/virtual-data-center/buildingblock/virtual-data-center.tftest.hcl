
run "verify" {
  variables {
    aws_account_id = "490004649140"
    contract_id    = "32373825"
    workspace_id   = "ionos"
    project_id     = "testvdc"
    users = [
      {
        meshIdentifier = "identifier1"
        username       = "likvid-daniela@meshcloud.io"
        firstName      = "likvid"
        lastName       = "daniela"
        email          = "likvid-daniela@meshcloud.io"
        euid           = "likvid-daniela@meshcloud.io"
        roles          = ["user"]
      },
      {
        meshIdentifier = "identifier1"
        username       = "likvid-tom@meshcloud.io"
        firstName      = "likvid"
        lastName       = "tom"
        email          = "likvid-tom@meshcloud.io"
        euid           = "likvid-tom@meshcloud.io"
        roles          = ["user"]
      },
      {
        meshIdentifier = "identifier1"
        username       = "likvid-anna2@meshcloud.io"
        firstName      = "likvid"
        lastName       = "anna"
        email          = "likvid-anna2@meshcloud.io"
        euid           = "likvid-anna2@meshcloud.io"
        roles          = ["admin"]
      }
    ]
  }

  assert {
    condition     = length(var.users) > 0
    error_message = "No users provided"
  }
}
