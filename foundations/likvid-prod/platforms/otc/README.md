# T Cloud Public (OTC)

T Cloud Public, formerly Open Telekom Cloud. The platform team works in the meshStack workspace
`otc-platform`, which `landingzone/` creates.

`e2e/` smoke tests the service building blocks the landing zone publishes: network, OBS bucket, RDS
and CCE. The nightly smoke-test workflow runs them on the tenant of the project `likvid-otc-e2e-dev`,
which `landingzone/e2e_fixture.tf` keeps. `hub.hcl` holds the hub ref both read, so bumping it means
applying `landingzone/` by hand as before.
