# Deployment rehearsal (simulation only)

Use Foundry without `--broadcast`, `--resume`, private keys, or keystores. The public owner must already hold the required tokens on chain 196. Use a distinct MetaMask account for the agent; the recipient may be the owner. No impersonated funding is added. The script stops if protocol implementation, fee, circuit, or allowance checks fail.

```bash
export DEPLOY_OWNER=0x1C78d228F991310939E8a6D7Bb1f3d608A2C31Ca
read -rp "Public agent address: " DEPLOY_AGENT
export DEPLOY_AGENT
export DEPLOY_RECIPIENT="$DEPLOY_OWNER"
forge script script/RehearseDeployment.s.sol:RehearseDeployment --rpc-url https://rpc.xlayer.tech --fork-block-number 77536724 --sender "$DEPLOY_OWNER" -vvv
```

All addresses and receipts from this run are simulated, not deployments. Do not reuse simulated processor addresses for actual transactions. The actual transaction sequence must recheck live fees, account, and receipt-derived addresses, and require individual MetaMask approvals. The agent's actual execution gas is separate. The rehearsal's on-chain simulation requires a working archive RPC and Foundry. This is not an independent audit.
