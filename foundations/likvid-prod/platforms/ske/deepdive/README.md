# SKE Platform DeepDive

A temporary platform for the deep dive "how to design landing zones with setup building blocks".
The platform `ske-deepdive` has no replicator. Its setup building block "SKE Platform DeepDive"
creates the namespace that the Kubernetes replicator creates on `ske-namespace`, and returns it as
the tenant's Platform Tenant ID.

Apply it by hand with the meshStack CLI login; the state stays local. Destroy it after the deep
dive.
