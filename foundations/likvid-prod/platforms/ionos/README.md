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
project's members. The state lives in the GCS bucket of the OTC and STACKIT platforms.

The building blocks sign in as a contract administrator, with two-factor authentication off. Its
password, unlike an API token, does not expire. `IONOS_USERNAME` and `IONOS_PASSWORD` are no GitHub
secrets, so apply it manually:

```sh
export IONOS_USERNAME=... IONOS_PASSWORD=...
terragrunt apply --working-dir foundations/likvid-prod/platforms/ionos/landingzone
```
