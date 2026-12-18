# IONOS

IONOS Cloud. The platform team works in the meshStack workspace `ionos-platform`, which
`landingzone/` creates.

Everything runs in contract no. 32373825 (MESHCLOUD-DEMO), which also hosts our OpenLDAP
instance. An IONOS Cloud username is unique across all contracts, so a user that exists in one
contract cannot be created in another; keeping a single contract avoids that for demos. The
contract also holds the datacenters of other meshStack instances, so ours carry the prefix
`likvid`.

## Landing zone from the hub

`landingzone/` orders the hub's reference architecture `ionos-landingzone` in `ionos-platform`. Its
building block registers the platform `likvid-ionos-cloud`, its landing zone and the building block
definition that creates a virtual datacenter per project, plus the IONOS Cloud users of the
project's members. It also offers all five service building blocks on the platform: Server,
Storage Bucket, PostgreSQL, Kubernetes and Container Registry. The state lives in the GCS bucket of
the OTC and STACKIT platforms.

The Datacenter and Storage Bucket building blocks sign in as the contract administrator
`apidemo@meshcloud.io`, with two-factor authentication off. Server, PostgreSQL, Kubernetes and
Container Registry sign in as a service user the landing zone creates, which is no administrator
and reaches only the datacenters of this landing zone. The hub's
[README](https://github.com/meshcloud/meshstack-hub/tree/main/reference-architectures/ionos-landingzone)
says why.

The administrator's credentials live in Vault with internal-cloudfoundation's, which shares the
contract, and are no GitHub secrets, so apply manually:

```sh
eval "$(cd ../internal-cloudfoundation/foundations/meshcloud-dev && source ./setup-env.sh >/dev/null &&
  printf 'export IONOS_USERNAME=%q IONOS_PASSWORD=%q\n' "$IONOS_USERNAME" "$IONOS_PASSWORD")"
source ./setup-env.sh
terragrunt apply --working-dir foundations/likvid-prod/platforms/ionos/landingzone
```

After the administrator's password changes, apply this again and approve the run in meshPanel: it
hands the new password to the Datacenter and Storage Bucket definitions.
