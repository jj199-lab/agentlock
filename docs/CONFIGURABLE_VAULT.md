# v0.6 configurable policy integration (fork validation pending)

The original mainnet vault is unchanged. ConfigurableAgentLockVault pins owner-selected circuit ID, hash, gate count, processor code hash, beacon implementation and payment cap. The ABI stays 12 inputs, 8 state bits and 1 output. The host independently enforces the cap, flags and safe arithmetic. It cannot prove that an arbitrary owner-supplied netlist implements the advertised cap; a mismatched circuit can deny service, and permissive output is constrained by the host. The registration test checks the processor's beacon slot using fork cheatcodes; the vault itself trusts the supplied beacon association, so independent deployment verification remains required. No claim of generalized malicious processor resistance.

The cap-40 JSON and Solidity fixture are generated from the browser compiler. Run `node scripts/generate-policy-fixture.mjs --check` to confirm exact equality. The fork registers the custom netlist using actual factory, material mint and tapeout interfaces with simulated treasury funding. It compares the new circuit with the existing mainnet baseline through two fresh configurable vaults. Both start at 100 units. Direct circuit checks isolate the policy behavior from the redundant Solidity cap. Five fork tests cover different policies, cumulative sequence, flags/boundaries, incorrect hash/gates, and host defense against an inconsistent cap manifest. No broadcast.

```bash
node scripts/generate-policy-fixture.mjs --check
forge test --match-contract CustomPolicyForkTest --fork-url https://rpc.xlayer.tech --fork-block-number 77543004 --threads 1 --compute-units-per-second 50 --rpc-timeout 120 -vv
```

The custom circuit and vault are not deployed on mainnet. This is research code, not audited.
