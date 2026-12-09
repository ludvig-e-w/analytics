# E&W Analytics changelog

## 2026-12-09: EW Consent loads E&W Analytics

- EW Consent can now load E&W Analytics itself on every visit (owner choice:
  cookie-free, count everyone), so a client site needs one snippet. Built in
  ew-consent PR #1; the guide in `ew/README.md` explains both setups.

## 2026-12-09: Live on Railway

- Deployed to Railway (owner choice) at https://analytics.e-w.dev with
  Postgres, ClickHouse and the app as three services with volumes; DNS on
  Vercel. Added `ew/railway.Dockerfile` (upstream Dockerfile without `VOLUME`,
  which Railway rejects) and a script that regenerates it.
- Created the E&W admin account and a `test.e-w.dev` site. Verified a pageview
  sent to the live endpoint shows up in the live dashboard.

## 2026-12-09: E&W build of Plausible CE

- Restyled in the E&W mini app look (Squeeze and slide plugins): neutral greys,
  self-hosted Inter, ink/white pill buttons, 10px fields and 16px cards, soft
  ring shadows, and the house blue #0070EB for the graph, map and links. Light
  and dark both follow the system. Why: one look across E&W tools.
- Sentence-case tab and stat labels instead of spaced capitals (house rule).
- Renamed to E&W Analytics with the E&W wordmark and favicon; removed Plausible
  branding and the Plausible Cloud upsell. Why: Plausible's name and logo are
  trademarks, and clients should see our product.
- Replaced the marketing footer with a quiet footer that links to our public
  source code. Why: AGPL-3.0 requires offering the modified source to users.
- Added `ew/compose.yml` and `ew/.env.example` to run the full stack (Postgres,
  ClickHouse, app) locally and on a server, with Resend SMTP for email.
- Verified: Docker build with `MIX_ENV=ce`; sign-up, add site, install page and
  a 30-day dashboard with sample data in light and dark, desktop and phone; the
  built dashboard bundle contains no Enterprise (`extra/`) code.
