# Policy Release Gate (validation passed)

Compare two compiler-generated policy versions across the full finite one-step domain: 256 budgets × 256 amounts × 16 flag combinations = 1,048,576 cases. The engine evaluates serialized NAND/LATCH records in 32 parallel bit lanes, compares decisions and next-state outputs to an arithmetic oracle, counts changed permissions, and emits deterministic first counterexamples. The scalar evaluator is independently cross-checked in the test suite. A permission expansion is a review signal, not necessarily a vulnerability.

Run `node tests/policy-diff.mjs`. Three comparisons (40→60, 60→40, 40→40) target 3,145,728 comparison cases. Browser worker keeps the page responsive. Reports are local JSON, not signed certificates or on-chain attestations. Scope: generated cap policies with the fixed ABI; no arbitrary imported netlists, contract-level proof, or migration of live vaults. Existing mainnet contracts unchanged.

Differentiation hypothesis: release regression analysis and concrete authorization-delta evidence, distinct from ordinary payment simulations and generic circuit equivalence tools. Competitor feature absence is not established by public documentation alone.

## Recorded results

Operator Node run at commit 970abbe: all three comparisons passed (3,145,728 comparison cases, zero oracle and state mismatches). 40→60: 4,110 expansions; 60→40: 4,110 restrictions; 40→40: no changes. First witness budget 41, amount 41, flags 15. Static build succeeded; browser runtime remains to be checked. See web/benchmark.json.

## CI-compatible release command

`node scripts/policy-release.mjs 40 60` prints a JSON report and exits 3 on a permission expansion. Exit 2 indicates oracle/state mismatch, 64 invalid input, 0 accepted comparison. `--allow-expansion` explicitly permits an intentional expansion; it never overrides a mismatch. Run `node tests/policy-release-cli.mjs` to test the exit-code contract. Operator run at commit 1c6d382: five CLI acceptance tests passed (exit codes 3, 0, 0, 0, 64). Mismatch exit 2 is not exercised by those tests. No hosted CI workflow is configured here.
