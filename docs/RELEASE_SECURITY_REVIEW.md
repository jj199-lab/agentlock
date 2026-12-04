# Application release source review — 2026-12-04

Scope: worker.mjs, agent-proposal.mjs, wallet.mjs, wallet-ui.mjs, app.mjs, Wrangler configuration at a7b174f. This is a maintainer-assisted source review, not an independent audit, penetration test or production assurance.

## Evidence
Five operator-exported live inference records are preserved in evidence/ai-replays with SHA-256 fingerprints measured from the uploaded files. Run node tests/ai-replay-evidence.mjs to verify byte integrity and replay the actual compiled circuit. The records are unsigned browser exports; hashes preserve integrity after collection, not provider provenance. Five distinct prompts, one allowed and four denied; each starts from synthetic budget 100 and nonce 0. No transactions or actual funds. Do not combine the local AI demonstration with the separate manually signed mainnet transaction as if they were one end-to-end execution.

## Review findings
- Read-only RPC session race: app previously dereferenced the selected provider for every queued call. A network/account change could mix results. This release pins provider and session epoch per operation, invalidates on wallet change, checks network again before a successful live read/preflight. Browser race tests pending. This is evidence reliability, not a contract authorization bypass.
- Wallet switch completion race: recheck session epoch after asynchronous chain read; reject malformed chain events. Browser tests pending.
- Legacy signing studios use window.ethereum, not the global selected provider. Existing designated-account, network and transaction checks remain. This is unresolved provider UX ambiguity; use one injected wallet at a time for legacy studio operations. Do not claim OKX signing integration has been tested.
- AI endpoint uses fixed context, exact schema, independent arithmetic check, secret-gated calls, same-origin check and bounded input/output. No signing tools. Model output can misinterpret intent or propose an allowed but undesired payment. Local authorization is not intent verification.
- Rate limit is not globally consistent; keep access code private and stay on Workers Free. Disable live inference after judging. No automated model retries. No hard global inference budget in this release.
- Exports are unsigned; no claim of cryptographic authentication of the provider.
- Configuration defaults off; Git deployments can reset activation. Recheck endpoint after each deploy and restore true only for controlled free-plan demonstrations.
- Provider discovery is extension-specific; session restoration can be ambiguous if provider enumeration changes. No WalletConnect or EIP-6963 completeness claim.
- No independent audit. Original on-chain threat model and limitations remain. No contract changes or new deployment in this release.

## Release acceptance remaining
Run syntax/build, AI proposal and replay tests; confirm all public assets and docs; actual OKX/MetaMask connections and chain switching; iOS scrolling; repeat live AI after deployment; verify signing studios only read/prepare unless explicit expenditure approved. Independent external review remains outstanding.
