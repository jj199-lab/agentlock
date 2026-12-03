# Solidity vs TapeOut execution benchmark

Run the matched-policy comparison on an X Layer fork pinned at block 77543004. It creates two disposable local vaults with the same agent, payment adapter, recipient, budget, nonce and funding. The TapeOut path calls the actual registered processor and retains its deployed safety checks; the Solidity baseline removes only processor-specific checks and computes the same budget transition directly. Both paths validate expected outcomes, custom denial errors, balances and state.

The measured region is the external vault call plus its immediate caller overhead; it excludes setup, transaction intrinsic gas and fee-market pricing. Each scenario is a separate Foundry test. Snapshot restoration and explicit account cooling reduce order effects; storage warmth and fork/test harness differences can still affect measurements, so do not present these as exact transaction gas or a formal performance proof. The comparison includes netlist integrity checks and evaluator overhead, not just the arithmetic circuit. Deployment gas and custom circuit registration are not measured here.

Run:
```bash
forge test --match-contract PolicyGasBenchmarkTest --fork-url https://rpc.xlayer.tech --fork-block-number 77543004 --threads 1 --compute-units-per-second 50 --rpc-timeout 120 -vv
```

No broadcast or additional funding. The baseline is test-only, not a production contract. Results pending execution. TapeOut is expected to cost more gas; its proposed value is deterministic, inspectable, portable policy artifacts rather than cheaper arithmetic. Custom compiled circuits are not yet registered or integrated with a compatible host.
