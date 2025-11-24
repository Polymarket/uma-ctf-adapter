#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status.
# Exit if attempting to use an unset variable.
# Exit if any command in a pipeline fails.
set -euo pipefail

# Load environment variables (PK, RPC_URL, ADMIN, etc.)
# IMPORTANT: Ensure the .env file is NEVER committed to a public repository.
source .env

echo "--- UMA CTF ADAPTER DEPLOYMENT ---"

# Log deployment arguments read from .env
echo "Deployment Arguments:
  Admin: ${ADMIN}
  ConditionalTokensFramework (CTF): ${CTF}
  Finder: ${FINDER}
  OptimisticOracle: ${OPTIMISTIC_ORACLE}
"


# 1. Execute Forge Script Deployment
echo "Executing forge script DeployAdapter..."

# Execute deployment and capture the full JSON output.
# The `deployAdapter` function signature is explicitly passed using -s.
DEPLOY_OUTPUT=$(forge script DeployAdapter \
    --private-key "${PK}" \
    --rpc-url "${RPC_URL}" \
    --json \
    --broadcast \
    -s "deployAdapter(address,address,address,address)" "${ADMIN}" "${CTF}" "${FINDER}" "${OPTIMISTIC_ORACLE}")

# Check if the deployment returned a critical error (e.g., failed to connect or failed transaction)
if [ $? -ne 0 ]; then
    echo "ERROR: Forge script deployment failed." >&2
    # Output the captured error message if available
    echo "${DEPLOY_OUTPUT}" >&2
    exit 1
fi

echo "Deployment transaction broadcasted successfully."

# 2. Extract Deployed Adapter Address
# Use jq directly on the DEPLOY_OUTPUT to reliably extract the returned adapter address.
ADAPTER_ADDRESS=$(echo "${DEPLOY_OUTPUT}" | jq -r '.returns.adapter.value')

if [ -z "${ADAPTER_ADDRESS}" ] || [ "${ADAPTER_ADDRESS}" == "null" ]; then
    echo "ERROR: Failed to parse ADAPTER address from forge output." >&2
    echo "Full Forge Output (for debugging):" >&2
    echo "${DEPLOY_OUTPUT}" >&2
    exit 1
fi

echo "Adapter deployed successfully at: ${ADAPTER_ADDRESS}"

echo "--- COMPLETE ---"
