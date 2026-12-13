# goIRL fork of Selkies

The goIRL desktop image (ARV-Live/goirl-debian) runs an **unmodified upstream
Selkies release bundle** (`selkies-<version>-x86_64-linux-gnu.tar.gz`, checked
against the release's `SHA256SUMS`) and serves **this fork's web client** from
it with `SELKIES_WEB_ROOT`. Only the web client is built here; the Rust server
is upstream's.

## What the fork changes

| Change | Files |
| --- | --- |
| goIRL design (the dashboard's "Signalweg" tokens: greys, cyan `#11adc9`, Inter, 6px) over the kit and sidebar palettes | `web/selkies-dashboard/src/goirl-theme.css`, one import in `src/index.css` |
| goIRL mark instead of the Selkies mark | `web/selkies-dashboard/src/components/logo.tsx` |
| Dark theme by default | `web/selkies-dashboard/src/App.tsx` |
| Stream figures strip on by default, small and translucent | `src/state/dashboard.tsx`, `goirl-theme.css` |
| Stream capped at 2560x1600 and scaled up to fill larger windows: the NVIDIA driver caps a headless T4's X screen there, and upstream's resize fails beyond it | `web/selkies-web-core/lib/stream-density.ts`, `selkies-ws-core.ts` (`handleResizeUI`), `selkies-wr-core.ts` |
| Sidebar 320px wide (upstream 280px); a small "Powered by Selkies" credit in place of upstream's paper link | `goirl-theme.css`, `src/panels/shortcuts.tsx` (`CreditLink`), `src/layouts/sidebar/index.tsx`, `src/panels/toolbox.tsx` |
| Icons, manifest, page title, release packaging | `goirl/build-web.sh`, `goirl/brand/`, `.github/workflows/goirl-web.yaml` |

The server side is set by the image, not built in: `SELKIES_UI_TITLE="goIRL Desktop"`,
`SELKIES_WEB_ROOT=<unpacked client>`.

## Release

Tag `goirl-v<upstream>-<n>` (for example `goirl-v2.3.0-1`) on the branch that
carries the changes. The workflow builds the client, runs the type check and
lint, and attaches `goirl-selkies-web-<version>.tar.gz` and its `.sha256` to
the release. goirl-debian pins both the upstream bundle and this archive by
version and SHA-256.

## Updating upstream

```bash
git fetch upstream tag <release>
git merge <release>
```

Conflicts stay small: the theme is its own file, the other changes are a few
lines each. After the merge, rebuild (`sh goirl/build-web.sh <version>`) and
check that `capStreamSize` is still the single place the stream size is capped.

## Local test

`goirl/build-web.sh` needs Node 26 (or 24 with type stripping) and
`rsvg-convert`. For a quick look without the icons:

```bash
sh scripts/ci/build-web.sh
selkies --web-root="$PWD/dist/web" ...
```
