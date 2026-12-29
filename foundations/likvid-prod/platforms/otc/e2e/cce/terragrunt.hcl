# The smoke-test workflow queues every unit that reads smoke.hcl, so this include has to stay here.
include "smoke" {
  path = find_in_parent_folders("smoke.hcl")
}

include "e2e" {
  path = find_in_parent_folders("e2e.hcl")
}
