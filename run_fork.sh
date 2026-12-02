#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
[[ -f src/ITapeOut.sol && -f circuits/policy.json ]] || { echo 'Run inside AgentLock v0.1'; exit 1; }
RPC=${XLAYER_RPC_URL:-https://rpc.xlayer.tech}
[[ $(cast chain-id --rpc-url "$RPC") == 196 ]] || { echo 'Wrong chain'; exit 1; }
forge test --fork-url "$RPC" --fork-block-number "${FORK_BLOCK:-77458912}" --match-contract TapeOutForkTest -vvv
