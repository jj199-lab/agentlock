# Pre-submission review — 3 December 2026

Scope: source review of original and configurable vaults, DemoPayment, browser lab and compiler UI; operator-reported test evidence; official competition page and public competitor documentation. Not an independent audit or browser runtime test.

## Release risks

| Priority | Finding | Disposition |
|---|---|---|
| P0 | Public site could not be retrieved by reviewer; Cloudflare latest runtime and mobile behavior unconfirmed. | Operator smoke test in clean browser; no wallet needed for compiler/evidence. |
| P0 | Repository was private at last known access check; judges may be unable to reproduce. | Review tracked files and history for secrets before granting access; confirm submission link in private window. |
| P1 | Processor beacon association is supplied by deployer; checking its implementation and proxy code hash is not proof of actual implementation routing. | Trust factory and verified deployment evidence; document limitation. Do not claim arbitrary processor safety. |
| P1 | Owner-chosen netlist and cap are not formally bound semantically. | Host independently limits permissive output; arbitrary policy can deny service. Verify compiler artifact and manifest before registration. |
| P1 | Payment adapter code hash alone does not prove behavior for arbitrary targets, especially proxies; owner must choose the known fixed DemoPayment adapter. | Keep bounded demo scope. No arbitrary calls or production funds. |
| P1 | Static calls to processor may revert or consume gas; integrity changes can disable execution. | Fail closed; owner can revoke and recover without processor dependency, subject to owner receiving funds. |
| P1 | Owner can change recipients and revoke; callbacks from an owner-controlled contract may change admin state during payment. | Trust owner; prefer EOA roles for demo; review admin reentrancy before production. |
| P1 | No replenishment of authorization budget; extra deposits are not spendable by agent beyond remaining authorization. | Explain owner revocation/recovery and fixed lifetime budget. |
| P1 | Generic RPC revert previously labeled as policy denial in UI. | Change to unclassified revert; reproducible benchmark checks Denied selector. |
| P1 | 19 lint warnings across two vaults and adapter; no independent audit. | Disclose; explicit amount bounds and execution lock address some warnings but do not prove safety. |
| P1 | Mainnet receipt/getter/hash verification does not establish source-to-bytecode equivalence. | Compare creation bytecode and constructor arguments against reproducible build; do not claim verified source. |
| P2 | Payment economics: 7.67x call-region gas for accepted payment; no autonomous AI integration or real customers. | Position as policy development and verification tooling; validate willingness to pay before scaling. |

## Competition strategy

Official criteria: commercial potential, innovation, ecosystem integration, readiness/UX and demo video. Official deadline Dec 7 2026 23:59 UTC, provisional. https://web3.okx.com/xlayer/build-x-series ; linked submission https://forms.gle/EoDNbxQ65dev1wFd9 (form content not accessible to reviewer).

Fusebox advertises a no-code studio, agent integrations, composable payment guards and circuit royalties: https://github.com/0xdopewilly/fusebox and https://fusebox-xlayer.vercel.app/docs. Do not claim first or unique agent payment circuit compiler. Differentiation hypothesis: verification-first development workflow, reproducible generated artifacts, arithmetic oracle, direct circuit and host parity, transparent cost comparison.

Initial customer: X Layer agent developers and wallet teams testing bounded payout integrations. Proposed acquisition: open-source CLI/browser demo, TapeOut developer community, direct pilot outreach. Proposed monetization: paid CI verification/reporting and integration support; no current revenue or customer validation. Avoid per-micropayment fees until execution economics support it.

## Release checklist

- Verify homepage, policy compiler, evidence JSON links and mobile navigation in clean browser.
- Check cap 40 vs 41 rejection and compile/export; confirm no wallet prompts.
- Confirm repository accessibility and absence of secrets in tracked history.
- Record a <=3 minute video: problem, compiler, 40/41 fork differentiation, mined receipt, gas tradeoff, target customers and business model.
- Provide processor 0x8d574785bf20248f6343ada7e651f798cd7d98a1, circuit ID 1, vault 0xf631765a48f373b00cdb051248261a1488db2794, website and receipt link.
- Label custom circuit fork-only; mainnet payment manually signed; no security guarantee.
- Inspect form fields and submit before deadline; preserve confirmation.
