# Agent notes: E&W Analytics

This repo is E&W's fork of Plausible Community Edition. Read `ew/README.md`
first: it lists every E&W change, the license rules and how to run it.

- Build only the free edition (`MIX_ENV=ce`, the Dockerfile default). Never use
  or ship code from `extra/` or `assets/js/dashboard/extra/` (Plausible's
  proprietary Enterprise code).
- Keep the footer source-code link and keep `github.com/ludvig-e-w/analytics`
  public (AGPL-3.0 section 13).
- Never show "Plausible" as our product name or use its logo (trademark).
- Put style changes in `assets/css/ew-theme.css` before touching upstream files,
  so upstream updates keep merging. Record E&W changes in `ew/CHANGELOG.md`, not
  the upstream `CHANGELOG.md`.
- Status: running at https://analytics.e-w.dev on Railway, not shared with
  clients yet, so commit to `master` directly. Once clients use it, switch to
  branches and PRs. Deploy steps are in `ew/README.md`. Run locally with Docker;
  no Elixir install is needed.
