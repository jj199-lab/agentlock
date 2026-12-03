# Attack Lab (validation passed)

Breadth-first search over reachable 8-bit budget states. Each reached state evaluates all 256 amounts through actual serialized NAND/LATCH gates with valid host flags. An independent arithmetic oracle checks decision and next-state invariants. Accepted positive payments create directed edges to lower budget states. BFS gives the minimum accepted transaction count to each state; the horizon frontier uses those distances rather than enumerating redundant histories. Witnesses are replayed through the circuit evaluator.

Assumptions: authorized active agent, permitted target/recipient, fresh nonce on each accepted request, sufficient native balance and successful adapter. No replenishment, gas costs, owner changes, timing or arbitrary external contract behavior. An exposure threshold is an analysis objective, not a protocol restriction; authorized splitting is not theft or a contract vulnerability. This feature cannot establish security of arbitrary imported circuits or deployed contracts.

Run `node tests/attack-lab.mjs`. Eleven scenarios check the graph against an arithmetic oracle, including cap 1, cap 255, zero budget, zero horizon and impossible thresholds. Four invalid-input checks. The browser worker provides local analysis and JSON export. No wallet or transactions required.

## Recorded results

Operator run at b87a1f0: 11 scenarios and four invalid-input checks passed; 315,136 transition evaluations across runs (not unique). The cap-40 budget-100 shortest exhaustion witness is 20, 40, 40. Cap 60 reduces the minimum count from three to two. Static build passed. Browser runtime remains unverified.
