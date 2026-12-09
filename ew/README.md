# E&W Analytics

Cookie-free website statistics for E&W client sites. It is our own build of
[Plausible Community Edition](https://github.com/plausible/analytics) (CE),
restyled in the E&W mini app look and branded E&W Analytics.

Everything E&W-specific is kept small so upstream updates still merge:

| What | Where |
| --- | --- |
| Look (colours, Inter, pill buttons, soft corners, light and dark) | `assets/css/ew-theme.css`, plus 5 shade lines in `assets/css/app.css` |
| Graph and map blue, loading bar, sentence-case labels | `assets/js/dashboard/stats/graph/main-graph.tsx`, `stats/locations/world-map-svg.tsx`, `components/tabs.tsx`, `stats/graph/top-stats.js`, `components/popover.tsx`, `assets/js/liveview/live_socket.js` |
| Name and logo (E&W wordmark, favicons, page titles) | `lib/plausible.ex` (`product_name`), `lib/plausible_web/components/layout.ex`, `priv/static/images/ce/`, layout templates |
| Footer with the source-code link (required by AGPL) | `lib/plausible_web/components/layouts/footer.html.heex` |
| Self-hosted font (no Google requests) | `priv/static/images/fonts/` (Inter, SIL OFL) |
| Run and deploy | `ew/compose.yml`, `ew/.env.example`, `ew/clickhouse/` |

## License: what we may and must do

- **The app is AGPL-3.0.** We may self-host it, change it, and offer it to
  clients for free or for money. The license allows charging.
- **We must share our changes.** Anyone who uses our modified version over the
  network must be able to get its source. The footer links to our public fork,
  `github.com/ludvig-e-w/analytics`. Keep that repo public and keep the link.
  Keep `LICENSE.md` and the copyright notices.
- **Only the free edition.** The `extra/` folders (`extra/` and
  `assets/js/dashboard/extra/`) are Plausible's paid Enterprise code with no
  license to use. We always build with `MIX_ENV=ce` (the Dockerfile default),
  which leaves them out. That means no funnels, revenue goals, SSO or Sites API.
  Never switch the build to the paid edition.
- **Not called Plausible.** "Plausible" and its logo are trademarks. We show our
  own name; saying it is built on Plausible CE is fine (the footer does).
- **The tracking script on client sites is MIT**, so adding it to a client site
  creates no license duty for that site.
- **E&W becomes a data processor** for each client whose stats we host. Paid or
  free, sign a data processing agreement (DPA) with the client. No cookies and
  no personal data are stored; visitor counting uses a daily rotating hash.
- CE has no billing. If we charge, we invoice outside the app.

## Run locally

Docker must be running.

```bash
docker build -t ew-analytics:dev .
cp ew/.env.example ew/.env   # then fill in SECRET_KEY_BASE, TOTP_VAULT_KEY, POSTGRES_PASSWORD
docker compose -f ew/compose.yml --env-file ew/.env up -d
open http://localhost:8000
```

Set `DISABLE_REGISTRATION=false` locally to create the first account at
`/register`. Stop with `docker compose -f ew/compose.yml down` (add `-v` only to
wipe all local data).

## Production: Railway

Live at **https://analytics.e-w.dev** (owner decision 2026-12-09: Railway).
Railway project `ew-analytics` in the ludvig-e-w workspace, three services:

| Service | Source | Volume |
| --- | --- | --- |
| `postgres` | image `postgres:16-alpine` | `/var/lib/postgresql/data` |
| `clickhouse` | image `clickhouse/clickhouse-server:24.12-alpine` | `/var/lib/clickhouse` |
| `app` | this repo, built from `ew/railway.Dockerfile` | `/var/lib/plausible` |

- DNS: `analytics` CNAME and `_railway-verify.analytics` TXT on `e-w.dev`
  (Vercel DNS, team "Ludvig's projects").
- App variables: `BASE_URL`, `SECRET_KEY_BASE`, `TOTP_VAULT_KEY`, `DATABASE_URL`,
  `CLICKHOUSE_DATABASE_URL` (private `*.railway.internal` hosts),
  `DISABLE_REGISTRATION=invite_only`, `RAILWAY_DOCKERFILE_PATH`,
  `RAILWAY_RUN_UID=0` (the volume is root-owned), mail settings. Start command
  creates and migrates the databases, then runs. Health check
  `/api/system/health/ready`.
- Admin account: ludvig@ew.studio; the password is in this Mac's keychain, item
  `ew-analytics-admin`. Clients are invited per site (Site settings, People).
- Email: Resend SMTP (`SMTP_HOST_ADDR=smtp.resend.com`, port 465, user
  `resend`, password = a Resend API key), sender `info@ew.studio`.
- Deploy a new version: commit, push, then
  `RAILWAY_TOKEN=<project token> railway up --service app --detach`.
  The project token lives in `~/.t3/userdata/secrets/files/` on the Mac mini.
- `ew/railway.Dockerfile` is the upstream `Dockerfile` without its `VOLUME`
  line (Railway rejects it). After merging upstream, run
  `ew/sync-railway-dockerfile.sh`.
- Backups: Railway volume backups for `postgres` (accounts, sites) and
  `clickhouse` (the stats).
- Updates: merge upstream `plausible/analytics` into the fork, rebuild, deploy.
  The E&W files above are the only places conflicts can appear. Push before
  each deploy so the public source matches what runs (AGPL).

`ew/compose.yml` runs the same stack on any Docker server if we ever move.

## Add it to a client site

1. In E&W Analytics: Add site, enter the domain (without `www`).
2. Copy the snippet it shows into the site's `<head>` (Webflow: Site settings,
   Custom code, Head code; Next.js: the root layout).
3. Invite the client under Site settings, People.

## Connect it to EW Consent

E&W Analytics sets no cookies and stores no personal data, so it does not need
cookie consent in the way Google Analytics and Meta Pixel do.

1. **Built into EW Consent (recommended once released):** in EW Consent, open
   the site, go to **Website → E&W Analytics snippet** and paste the snippet
   from this app. The EW Consent embed then loads it on every visit, so the
   site needs only the EW Consent snippet. Remove any separate E&W Analytics
   snippet so visits are not counted twice. Built in
   [ew-consent PR #1](https://github.com/ludvig-e-w/ew-consent/pull/1).
2. **Without EW Consent:** paste the E&W Analytics snippet in the site head. It
   always counts visits.

Either way, list it in the site's privacy policy as cookie-free statistics. A
site with a Content Security Policy must allow `https://analytics.e-w.dev` in
`script-src` and `connect-src`.
