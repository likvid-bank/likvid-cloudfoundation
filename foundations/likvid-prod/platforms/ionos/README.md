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

We currently have an IONOS contract no. 34858204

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

Apply it manually with an API token of `likvid-api@meshcloud.io`, a contract administrator. The
building block definition keeps the token, which expires after a year at most, so generate a new
one and apply again before then:

```sh
export IONOS_TOKEN=$(curl -s -u "likvid-api@meshcloud.io:$IONOS_PASSWORD" "https://api.ionos.com/auth/v1/tokens/generate?ttl=1Y" | jq -r '.token')
terragrunt apply --working-dir foundations/likvid-prod/platforms/ionos/landingzone
```
