---
# WORKAROUND as IONOS is not supported
aws:
  accountId: "xxx"
  accountAccessRole: "xxx"
cli:
  aws:
    AWS_PROFILE: xxx
    AWS_REGION: xxx
---


# IONOS

In IONOS Cloud, a "contract" refers to the agreement or subscription plan that you have with them for using their cloud services. It outlines the terms, conditions, and pricing for the resources and features you're entitled to use within the IONOS cloud platform.

Everything runs in contract no. 32373825 (MESHCLOUD-DEMO), which also hosts our OpenLDAP
instance. An IONOS Cloud username is unique across all contracts, so a user that exists in one
contract cannot be created in another; keeping a single contract avoids that for demos.

## Billing Account

TBD

## Landing zone from the hub

`landingzone/` creates the meshStack workspace `ionos-platform`, where the platform team works, and
deploys the hub module `ionos/datacenter` into it: the platform `likvid-ionos`, its landing zone
and the building block definition that creates a virtual datacenter per project, plus the IONOS
Cloud users of the project's members. It replaces the `kit/ionos` building blocks and the
`ionos-cp-workflow.yml` user workaround, which stay until the Likvid Gov Guard tenants on
`meshcloud-ionos-dev.sovereign` have moved. Unlike them, it keeps its state in the GCS bucket
of the OTC and STACKIT platforms, not in AWS S3.

Apply it manually with an API token of an administrator of contract 32373825. The
building block definition keeps the token, which expires after a year at most, so generate a new
one and apply again before then:

```sh
# ttl is in seconds; the API rejects `ttl=1Y` with a 404. `-f` and `jq -e` fail instead of
# exporting the string "null" as the token.
export IONOS_TOKEN=$(curl -sf -u "$IONOS_USERNAME:$IONOS_PASSWORD" "https://api.ionos.com/auth/v1/tokens/generate?ttl=31536000" | jq -er '.token')
terragrunt apply --working-dir foundations/likvid-prod/platforms/ionos/landingzone
```
