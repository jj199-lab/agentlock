# Solidity vs TapeOut execution benchmark

Run the matched-policy comparison on an X Layer fork pinned at block 77543004. It creates two disposable local vaults with the same agent, payment adapter, recipient, budget, nonce and funding. The TapeOut path calls the actual registered processor and retains its deployed safety checks; the Solidity baseline removes only processor-specific checks and computes the same budget transition directly. Both paths validate expected outcomes, custom denial errors, balances and state.

The measured region is the external vault call plus its immediate caller overhead; it excludes setup, transaction intrinsic gas and fee-market pricing. Each scenario is a separate Foundry test. Snapshot restoration and explicit account cooling reduce order effects; storage warmth and fork/test harness differences can still affect measurements, so do not present these as exact transaction gas or a formal performance proof. The comparison includes netlist integrity checks and evaluator overhead, not just the arithmetic circuit. Deployment gas and custom circuit registration are not measured here.

Run:
```bash
forge test --match-contract PolicyGasBenchmarkTest --fork-url https://rpc.xlayer.tech --fork-block-number 77543004 --threads 1 --compute-units-per-second 50 --rpc-timeout 120 -vv
```

No broadcast or additional funding. The baseline is test-only, not a production contract. Operator run at commit 33be1ea: 9 passed, 0 failed, 0 skipped. TapeOut is expected to cost more gas; its proposed value is deterministic, inspectable, portable policy artifacts rather than cheaper arithmetic. Custom compiled circuits are not yet registered or integrated with a compatible host.

## Recorded results

| Scenario | TapeOut gas | Solidity gas | Ratio |
|---|---:|---:|---:|
| Authorized payment | 613,367 | 80,021 | 7.67x |
| Unauthorized caller | 567,481 | 32,878 | 17.26x |
| Exact budget | 612,162 | 80,021 | 7.65x |
| Future nonce | 567,515 | 32,915 | 17.24x |
| Over budget | 567,977 | 35,069 | 16.20x |
| Unauthorized recipient | 567,490 | 32,890 | 17.25x |
| Revoked agent | 567,504 | 32,901 | 17.25x |
| Wrong target | 564,602 | 29,999 | 18.82x |
| Zero amount | 567,452 | 32,929 | 17.23x |

The measured extra gas includes processor integrity checks and evaluation. It does not isolate pure gate execution. Foundry compilation succeeded with ten existing production-contract lint warnings; they are not a clean audit result. The baseline is more economical for this fixed policy.
