#!/usr/bin/env bash
set -euo pipefail
RPC=${XLAYER_RPC_URL:-https://rpc.xlayer.tech}
F=0x1f09daefa827f02cbb40967cc91b259763760761
B=0xf70d1ed4f62CF3780157B0b421b7E2F45bD0991C
S=0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc
[[ $(cast chain-id --rpc-url "$RPC") == 196 ]] || { echo 'Wrong chain'; exit 1; }
BLOCK=$(cast block-number --rpc-url "$RPC")
call(){ cast call "$@" --rpc-url "$RPC" --block "$BLOCK"; }
echo "block=$BLOCK"
[[ $(cast code "$F" --rpc-url "$RPC" --block "$BLOCK") != 0x ]]
echo 'factory implementation:'; cast storage "$F" "$S" --rpc-url "$RPC" --block "$BLOCK"
echo 'circuit beacon implementation:'; call "$B" 'implementation()(address)'
echo 'deploy fee (BEM base units):'; call "$F" 'deployFee()(uint256)'
echo 'protocol fee (BEM base units):'; call "$F" 'protocolFee()(uint256)'
echo 'processor count:'; call "$F" 'cpuCount()(uint256)'
P=$(call "$F" 'cpuAt(uint256)(address)' 0)
echo "sample processor=$P"; call "$F" 'isCPU(address)(bool)' "$P"
echo 'sample tapeout fee wei:'; call "$P" 'TAPEOUT_FEE()(uint256)'
echo 'Read only; no signing or deployment performed.'
