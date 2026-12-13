#!/bin/sh
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.
#
# Build the goIRL web client: upstream's build into dist/web, the goIRL brand
# laid over it, packed as dist/goirl-selkies-web-<version>.tar.gz with its
# SHA-256 beside it. The server (an unmodified upstream release bundle) serves
# the unpacked directory through --web-root / SELKIES_WEB_ROOT.
#
# Run from the repository root. Requires npm (Node 26, as upstream's CI) and
# rsvg-convert (librsvg2-bin) for the PNG icons.
#
# Usage: goirl/build-web.sh <version>
set -eux

version="${1:?usage: goirl/build-web.sh <version>}"
test -f Cargo.toml

sh scripts/ci/build-web.sh

web=dist/web
brand=goirl/brand

# Icons: the mark for the browser tab, the plated tile for the installed app.
rsvg-convert -w 192 -h 192 "$brand/goirl-mark.svg" -o "$web/icon.png"
rsvg-convert -w 512 -h 512 "$brand/goirl-icon.svg" -o "$web/icon-512.png"
rsvg-convert -w 32 -h 32 "$brand/goirl-icon.svg" -o "$web/favicon-32.png"
python3 - "$web/favicon-32.png" "$web/favicon.ico" <<'PY'
import struct, sys
# A single-image ICO that carries the PNG as it is (Vista+ ICO format).
png = open(sys.argv[1], 'rb').read()
header = struct.pack('<HHH', 0, 1, 1)
entry = struct.pack('<BBBBHHII', 32, 32, 0, 0, 1, 32, len(png), 6 + 16)
open(sys.argv[2], 'wb').write(header + entry + png)
PY
rm "$web/favicon-32.png"
cp "$brand/goirl-mark.svg" "$web/selkies.svg"

# The installed app's name, and the page title until the server's ui_title lands.
printf '%s' '{"name":"goIRL Desktop","short_name":"goIRL","display":"fullscreen","background_color":"#0b0b0c","theme_color":"#0b0b0c","icons":[{"src":"icon-512.png","type":"image/png","sizes":"512x512"}],"start_url":"."}' > "$web/manifest.json"
sed -i 's#<title>Selkies</title>#<title>goIRL Desktop</title>#' "$web/index.html"
grep -q '<title>goIRL Desktop</title>' "$web/index.html"

printf '%s\n' "$version" > "$web/GOIRL_VERSION"

archive="dist/goirl-selkies-web-${version}.tar.gz"
tar -C dist --sort=name --owner=0 --group=0 --numeric-owner --mtime='2026-01-01 00:00Z' \
    -czf "$archive" --transform "s#^web#goirl-selkies-web-${version}#" web
(cd dist && sha256sum "goirl-selkies-web-${version}.tar.gz" > "goirl-selkies-web-${version}.tar.gz.sha256")
cat "$archive.sha256"
