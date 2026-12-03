# Candidate circuit optimization (local validation passed; fork pending)

The candidate optimizer operates only on our compiler-generated circuits. It uses NAND constant folding, double-inversion removal, commutative common-subexpression reuse and dead combinational gate elimination. It preserves all eight latch positions and appends an explicit output buffer to preserve the last-gate output convention. The original compiler and deployed netlist are unchanged.

Run `node tests/policy-optimizer.mjs`. Six caps target 6,291,456 full-domain conformance cases, plus scalar original/candidate boundary cross-checks. A smaller netlist is not proof of reduced on-chain gas. Fork registration and matched processor/vault gas tests are required before claiming performance improvement. Candidate not used by website deployment or vault manifests.

Operator run at 0381756: six configurations passed 6,291,456 full-domain cases with zero mismatches. Original cap-40 fixture unchanged. Baseline cap 255: 213→164 elements, 205→156 NAND, 1467→1124 bytes.

## Fork experiment
Check the committed isolated fixture with `node scripts/generate-optimized-fixture.mjs --check`, then run `forge test --match-contract OptimizedPolicyForkTest --fork-url https://rpc.xlayer.tech --fork-block-number 77543004 --threads 1 --compute-units-per-second 50 --rpc-timeout 120 -vv`. Compare two instances of the same configurable host, cap 255, with the original registered baseline and fresh optimized circuit. Account cooling and snapshot restoration reduce order effects but storage warmth may differ; call-region measurements exclude registration and transaction intrinsic costs. No broadcast. The deterministic fixture is committed and checked against the optimizer.
