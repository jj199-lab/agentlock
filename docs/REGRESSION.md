# Regression benchmark (validation passed)
Seven fixed fixtures: clean, four missing authorization flags, cap expansion, stale least-significant next-state bit. Each uses actual serialized gate records and checks all 1,048,576 cases against a declared cap and flags specification. First witnesses are replayed with the scalar evaluator. Restricted JSON import limits ABI, record count, layout and file size; no arbitrary executable code or deployment. The Solidity test is a synthetic pure predicate comparison, not analysis of arbitrary Solidity or a deployed bug. Existing host independently enforces safety invariants. No claim that a circuit defect can bypass the host. Arena uses local gate evaluation; no live AI or on-chain attack. Operator Node run at 0780a78: seven fixtures (7,340,032 cases), six injected defects detected, nine Arena scenarios passed. Solidity run at 9fa5b98: two passed; recipient omission count 9,420. Release Gate rerun and static build passed. Browser acceptance for this release remains pending.


| Fixture | False allows | State mismatches |
|---|---:|---:|
| clean | 0 | 0 |
| recipient | 9420 | 9420 |
| nonce | 9420 | 9420 |
| caller | 9420 | 9420 |
| target | 9420 | 9420 |
| cap | 4110 | 4110 |
| state | 0 | 4720 |
