# Policy Release Gate (validation pending)

Compare two compiler-generated policy versions across the full finite one-step domain: 256 budgets × 256 amounts × 16 flag combinations = 1,048,576 cases. The engine evaluates serialized NAND/LATCH records in 32 parallel bit lanes, compares decisions and next-state outputs to an arithmetic oracle, counts changed permissions, and emits deterministic first counterexamples. The scalar evaluator is independently cross-checked in the test suite. A permission expansion is a review signal, not necessarily a vulnerability.

Run `node tests/policy-diff.mjs`. Three comparisons (40→60, 60→40, 40→40) target 3,145,728 comparison cases. Browser worker keeps the page responsive. Reports are local JSON, not signed certificates or on-chain attestations. Scope: generated cap policies with the fixed ABI; no arbitrary imported netlists, contract-level proof, or migration of live vaults. Existing mainnet contracts unchanged.

Differentiation hypothesis: release regression analysis and concrete authorization-delta evidence, distinct from ordinary payment simulations and generic circuit equivalence tools. Competitor feature absence is not established by public documentation alone.
