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

## Production

One small server with Docker runs it all (2 vCPU, 4 GB RAM is plenty for our
client sites). The same `compose.yml` is used, with:

- `BASE_URL=https://<analytics domain>` and a reverse proxy with HTTPS in front
  of port 8000 (Caddy is the simplest).
- `DISABLE_REGISTRATION=invite_only`: we create the E&W account, then invite
  each client to their own site with view access.
- `SMTP_*` filled with Resend's SMTP details so invites and password resets send.
- Backups: Postgres (accounts, sites) and the ClickHouse volume (the stats).
- Updates: merge upstream `plausible/analytics` into the fork, rebuild, restart.
  The E&W files above are the only places conflicts can appear.

## Add it to a client site

1. In E&W Analytics: Add site, enter the domain (without `www`).
2. Copy the snippet it shows into the site's `<head>` (Webflow: Site settings,
   Custom code, Head code; Next.js: the root layout).
3. Invite the client under Site settings, People.

## Connect it to EW Consent

E&W Analytics sets no cookies and stores no personal data, so it does not need
cookie consent in the way Google Analytics and Meta Pixel do. Two ways to run it
next to EW Consent:

1. **Works today, no change to EW Consent:** paste the E&W Analytics snippet in
   the head next to the EW Consent snippet. It always counts visits. List it in
   the site's privacy policy as cookie-free statistics. Recommended.
2. **Built into EW Consent (not built yet):** EW Consent gets an "E&W Analytics"
   option per site, next to GA4 and Meta Pixel, and loads the script itself.
   The designer then pastes only the EW Consent snippet. The open choice is
   whether it then counts every visitor (cookie-free) or only visitors who
   accept statistics.
