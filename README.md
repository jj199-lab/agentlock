# AgentLock — Circuit-backed authorization for restricted agents

Experimental X Layer / TapeOut hackathon prototype. Not audited; do not use for valuable assets.

[Execution laboratory](https://agentlock.gavriil.workers.dev/) · [Policy Studio](https://agentlock.gavriil.workers.dev/policy.html) · [Mainnet execution receipt](https://www.okx.com/web3/explorer/xlayer/tx/0xf2f7a306502754e765994f0b93be8fd214a8bd2f22a60055dcdc9409b387ec84) · [X / @AgentLockHQ](https://x.com/agentlockhq)

## What works

A restricted agent requests a payment; a fixed host derives four authorization flags and asks a registered NAND/LATCH circuit for a decision and next cumulative budget. The host independently validates the transition, pins processor implementation and netlist integrity, and atomically commits state and payment. Owner controls recipient approval and revocation. The demonstration uses native OKB, one unit = 10^12 wei. It is not an arbitrary-call wallet or autonomous on-chain AI service. An optional operator-gated live model sandbox generates fictional proposals for local circuit evaluation.

## Mainnet evidence

Chain 196; vault `0xf631765a48f373b00cdb051248261a1488db2794`; processor `0x8d574785bf20248f6343ada7e651f798cd7d98a1`; circuit 1 (205 NAND, 8 LATCH). Operator RPC verification: 10 deployment receipts, 3,133,237 gas, 0.00476252024 OKB execution fees. One mined agent payment of 40 units reduced budget 100 to 60 and nonce 0 to 1 at block 77543004; 610,592 gas, 0.00092809984 OKB execution fee. Nine read-only circuit/vault test cases matched at that block. See web/mainnet.json, web/execution.json and web/benchmark.json.

## Policy engineering

The offline browser compiler emits deterministic TAP-02 bytecode with a configurable per-payment cap and all four mandatory flags. Five cap configurations passed 329,555 local cases, including all budget/amount pairs with valid flags and invalid-flag boundary samples. The unrestricted cap reproduces the deployed netlist exactly. The cap-40 compiler artifact (238 elements) has been registered on an X Layer fork and integrated with a separate configurable vault; five integration tests passed at commit 11a6c6b. The original mainnet vault remains fixed and unchanged. Custom policies are not deployed on mainnet.

## Policy Release Gate

[Compare policy versions](https://agentlock.gavriil.workers.dev/policy-diff.html). Three exhaustive one-step comparisons passed across 3,145,728 input/state tuples, with zero oracle or next-state mismatches (operator run at 970abbe). Increasing cap 40 to 60 introduces 4,110 newly authorized combinations; the first witness is budget 41, amount 41, flags 15. Decreasing 60 to 40 removes the same combinations. Equal policies have identical decisions and states. Scope: generated cap policies, not arbitrary imported circuits or contract-level proof. See docs/POLICY_RELEASE_GATE.md.

## Attack Lab

[Explore cumulative exposure](https://agentlock.gavriil.workers.dev/attack-lab.html). Breadth-first search over actual compiled budget transitions derives shortest authorized spending sequences and exposure by transaction horizon. Eleven scenarios and four invalid-input checks passed at b87a1f0 (315,136 transition evaluations, including repeated configurations). This is local analysis of generated policies with valid flags, not a live attack or arbitrary contract analysis. See docs/ATTACK_LAB.md.

## Adversarial Arena and regression verification

Local compiled-circuit replay, restricted-ABI JSON artifact verification and seven controlled regression fixtures. See [Arena](https://agentlock.gavriil.workers.dev/arena.html), [Regression Lab](https://agentlock.gavriil.workers.dev/regression.html) and [Threat model](https://agentlock.gavriil.workers.dev/threat-model.html). Synthetic Solidity predicate tests illustrate the same missing-recipient defect; not arbitrary Solidity analysis. Seven fixtures passed expected outcomes (7,340,032 cases; six injected defects detected), nine Arena scenarios and two Solidity tests passed at 0780a78/9fa5b98. Existing mainnet contracts unchanged.

## Candidate circuit optimization

Six optimized policies passed 6,291,456 local conformance cases with zero decision/state mismatches. Baseline cap 255: 213→164 elements. Matched configurable-host fork benchmark: authorized 641,086 → 528,641 gas (17.54% reduction); exact budget 639,881 → 527,436; over-budget rejection 570,697 → 458,120 (19.73%). Six fork tests passed at b08b9ff; reverse-order measurements matched. These are call-region measurements, not transaction fees. The earlier 7.67× Solidity comparison uses a different host and is not directly comparable. Optimized circuit is fork-only. Deployed circuit unchanged. See docs/OPTIMIZATION.md.

## Reproduce

```bash
./run_checks.sh
node tests/policy-studio.mjs
node tests/policy-diff.mjs
node tests/policy-release-cli.mjs
node tests/attack-lab.mjs
node tests/regression.mjs
forge test --match-contract PolicyRegressionTest
node scripts/generate-policy-fixture.mjs --check
python3 scripts/verify_mainnet.py
python3 scripts/verify_execution.py
forge test --match-contract PolicyGasBenchmarkTest --fork-url https://rpc.xlayer.tech --fork-block-number 77543004 --threads 1 --compute-units-per-second 50 --rpc-timeout 120 -vv
forge test --match-contract CustomPolicyForkTest --fork-url https://rpc.xlayer.tech --fork-block-number 77543004 --threads 1 --compute-units-per-second 50 --rpc-timeout 120 -vv
node scripts/build-static.mjs
```

RPC and fork checks are read-only; no signing. See docs/PROTOCOL.md, docs/POLICY_STUDIO.md and docs/GAS_BENCHMARK.md and docs/CONFIGURABLE_VAULT.md.

## Tradeoffs and trust

Matched fork comparison: nine scenarios passed for both implementations; authorized payment call-region gas 613,367 vs 80,021 Solidity-only (7.67x). TapeOut does not reduce gas for this policy. The proposed value is reproducible, inspectable policy artifacts. The host duplicates spending invariants for defense in depth; processor upgrades or integrity failures can cause denial of service. No cryptographic proof, formal audit, or production security guarantee. Foundry emitted 19 lint warnings across the original vault, configurable vault and payment adapter in the v0.6 build. The agent payment was manually signed; autonomous on-chain orchestration is not implemented.

## Live AI proposal evidence

Five operator-exported records from Llama 3.1 8B Instruct Fast: one authorized payment (100→60 simulated units), four denied proposals (unapproved recipient, over cap, future nonce, wrong target; all 100→100). No real funds or signing in this sandbox. Records are unsigned, preserved with SHA-256 fingerprints; verify using `node tests/ai-replay-evidence.mjs`. See [Arena](https://agentlock.gavriil.workers.dev/arena.html#agent-lab), [developer docs](https://agentlock.gavriil.workers.dev/docs/) and `docs/RELEASE_SECURITY_REVIEW.md` for scope and limitations. Live inference is access-code gated and disabled by default.
