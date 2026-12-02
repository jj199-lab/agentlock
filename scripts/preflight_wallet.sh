#!/usr/bin/env bash
# Read-only wallet and protocol preflight. No signing, approvals or transactions.
set -euo pipefail
RPC=${XLAYER_RPC_URL:-https://rpc.xlayer.tech}
W=${1:-}
F=0x1f09daefa827f02cbb40967cc91b259763760761
B=0xf70d1ed4f62CF3780157B0b421b7E2F45bD0991C
BEM=0x60e62efa9405d6873c5deabd4e6cc91c25363952
S=0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc
[[ "$W" =~ ^0x[0-9a-fA-F]{40}$ && "$W" != 0x0000000000000000000000000000000000000000 ]] || { echo 'Usage: bash scripts/preflight_wallet.sh PUBLIC_WALLET_ADDRESS'; exit 1; }
[[ $(cast chain-id --rpc-url "$RPC") == 196 ]] || { echo 'Wrong chain'; exit 1; }
BLOCK=$(cast block-number --rpc-url "$RPC")
call(){ cast call "$@" --rpc-url "$RPC" --block "$BLOCK"; }
echo "chain=196 block=$BLOCK wallet=$W"
fiword=$(cast storage "$F" "$S" --rpc-url "$RPC" --block "$BLOCK")
impl=$(call "$B" 'implementation()(address)')
[[ ${fiword,,} == 0x000000000000000000000000336e9f0f4c3fee7c8c803377e4dea00293f4ae2a ]] || { echo 'Factory implementation changed; stop'; exit 1; }
[[ ${impl,,} == 0x977f217887e085d298cb3819cdad5a0ee35f29b2 ]] || { echo 'Circuit implementation changed; stop'; exit 1; }
echo 'Factory deploy fee (BEM base units):'; call "$F" 'deployFee()(uint256)'
echo 'Factory protocol fee (BEM base units):'; call "$F" 'protocolFee()(uint256)'
echo 'BEM decimals:'; call "$BEM" 'decimals()(uint8)'
echo 'Wallet BEM balance (base units):'; call "$BEM" 'balanceOf(address)(uint256)' "$W"
echo 'Wallet OKB balance (wei):'; cast balance "$W" --rpc-url "$RPC" --block "$BLOCK"
echo 'Current gas price (wei, not a gas estimate):'; cast gas-price --rpc-url "$RPC"
echo 'Existing factory allowance (BEM base units):'; call "$BEM" 'allowance(address,address)(uint256)' "$W" "$F"
P=$(call "$F" 'cpuAt(uint256)(address)' 0)
echo 'Sample processor TapeOut fee (OKB wei):'; call "$P" 'TAPEOUT_FEE()(uint256)'
echo 'Historical protocol-only minimum: 12000000 BEM base units + 1300000000000000 OKB wei.'
echo 'Mint fees, gas estimates and sufficient balances must be verified separately before broadcast.'
echo 'READ ONLY COMPLETE'
