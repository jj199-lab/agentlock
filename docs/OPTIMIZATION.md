# Candidate circuit optimization (validation pending)

The candidate optimizer operates only on our compiler-generated circuits. It uses NAND constant folding, double-inversion removal, commutative common-subexpression reuse and dead combinational gate elimination. It preserves all eight latch positions and appends an explicit output buffer to preserve the last-gate output convention. The original compiler and deployed netlist are unchanged.

Run `node tests/policy-optimizer.mjs`. Six caps target 6,291,456 full-domain conformance cases, plus scalar original/candidate boundary cross-checks. A smaller netlist is not proof of reduced on-chain gas. Fork registration and matched processor/vault gas tests are required before claiming performance improvement. Candidate not used by website deployment or vault manifests.
