#!/usr/bin/env bash
# This script loads credentials from Hashicorp Vault into (exported) env vars from the secret specified below:
vaultSecret=concourse/meshstack-dev/likvid-cloudfoundation

# Needs:
# * Hashicorp Vault CLI (command vault)
# * kubectl with access to the meshcloud internal infra kubernetes cluster hosting the Vault.

# Source this script into your local shell:
# > source setup-env.sh
# DO NOT execute this script (this script is intentionally marked non-executable).

# Prints the secret's keys and values as shell assignments.
vault_env() (
  set -euo pipefail

  # Find the correct kubectl context created by gcloud
  kubeContexts=$(kubectl config get-contexts -o name)
  kubeContext=$(grep -m1 '^gke_meshstack-infra.*_meshstack-infra$' <<<"${kubeContexts}" || true)
  if [[ -z "${kubeContext}" ]]; then
    echo "Failed to find kubectl context with prefix gke_meshstack-infra, try connecting by running: " >&2
    echo "gcloud container clusters get-credentials meshstack-infra --region europe-west3 --project meshstack-infra" >&2
    exit 1
  fi

  # Set up kubectl port-forward to vault with random local port
  kubectlOutput=$(mktemp)
  kubectl port-forward --context "${kubeContext}" -n vault-new svc/vault :8200 >"${kubectlOutput}" 2>&1 &
  kubectlPid=$!
  trap 'kill "${kubectlPid}" 2>/dev/null || true; rm -f "${kubectlOutput}"' EXIT

  # Wait for port-forward to establish and extract the local port
  for ((i = 10; i >= 0; i--)); do
    localVaultPort=$(sed -n 's/.*Forwarding from 127.0.0.1:\([0-9]*\).*/\1/p' "${kubectlOutput}" 2>/dev/null || true)
    if [[ -n "${localVaultPort}" ]]; then
      export VAULT_ADDR=http://localhost:${localVaultPort}
      echo "Opened port forward to meshstack-infra vault at ${VAULT_ADDR} (attempts left: ${i})" >&2
      break
    elif ((i == 0)); then
      echo "${i}: Failed to establish port-forward:" >&2
      cat "${kubectlOutput}" >&2
      exit 1
    fi
    sleep 0.5
  done

  # Check if vault is already logged in, if not login with OIDC
  if ! vault token lookup &>/dev/null; then
    vault login -method=oidc >&2
  fi

  secret=$(vault kv get -format=json "${vaultSecret}")
  echo "Exporting the following SENSITIVE environment variables: " >&2
  jq -r '.data.data | keys[]' <<<"${secret}" >&2
  jq -r '.data.data | to_entries[] | "\(.key)='\''\(.value)'\''"' <<<"${secret}"
)

vaultEnv=$(set -e; vault_env)
vaultStatus=$?
if ((vaultStatus == 0)); then
  set -a
  eval "${vaultEnv}"
  set +a
fi
unset -f vault_env
unset vaultEnv vaultStatus

# STACKIT unfortunately does not support a user-level auth, which is our default for local development work (CI uses WIF).
# By convention, we expect platform engineers to have a service account key in this location.
export STACKIT_SERVICE_ACCOUNT_KEY_PATH=~/.stackit/credentials.json

if [[ ! -f "${STACKIT_SERVICE_ACCOUNT_KEY_PATH}" ]]; then
  echo "" >&2
  echo "⚠️  STACKIT credentials file not found: ${STACKIT_SERVICE_ACCOUNT_KEY_PATH}" >&2
  echo "" >&2
  echo "STACKIT's OpenTofu provider does not support user-level auth." >&2
  echo "You need a service account key as a stand-in personal access token." >&2
  echo "" >&2
  echo "To create one:" >&2
  echo "  1. Go to https://portal.stackit.cloud → your project → Service Accounts" >&2
  echo "  2. Create a service account and assign it the same roles as your user" >&2
  echo "     (e.g. Project.Owner, or the specific roles for the resources you manage)" >&2
  echo "  3. Under the service account, create a key and download the JSON file" >&2
  echo "  4. Save it:" >&2
  echo "     mkdir -p ~/.stackit && cp <downloaded-key>.json ${STACKIT_SERVICE_ACCOUNT_KEY_PATH}" >&2
  echo "" >&2
fi
