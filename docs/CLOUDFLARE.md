# AgentLock v0.5 — static deployment

The site is static. No Node server, wallet secrets, RPC credentials or Worker are required on the hosting platform. Offline model works without a wallet; read-only live mode requires an injected wallet provider, a compatible deployed vault and an approved recipient. No transactions are broadcast. A local Anvil fork cannot be accessed by remote judges through static hosting alone.

Build from the project root with `node scripts/build-static.mjs` (requires Foundry cast locally to generate selectors). Upload the contents of `dist/` using Cloudflare Pages Direct Upload, or use `npx wrangler pages deploy dist --project-name agentlock` after creating and authenticating to the project. For newer Workers static assets deployments, use `npx wrangler deploy --name agentlock --assets ./dist` after checking account settings. Do not upload the repository, .env files or keys. Pages Direct Upload projects cannot later switch to Git integration in place.

Local preview: `python3 -m http.server 4173 --bind 127.0.0.1 --directory dist`.

Motion: original CSS 3D hero, procedural Canvas 2D iris, scroll-linked memory stack and closing flywheel. These are conceptual illustrations, not a gate-level visualization or WebGL meshes. Reduced-motion preference is respected. Browser verification was blocked by the execution environment. Existing codec tests pass; no live RPC or mainnet deployment was performed in this release.

Official hosting documentation: https://developers.cloudflare.com/pages/get-started/direct-upload/
