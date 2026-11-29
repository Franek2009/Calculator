#!/usr/bin/env bash
set -euo pipefail
version=${1:?version required}
out=${2:?output directory required}
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo 'Version must be X.Y.Z' >&2; exit 1; }
mkdir -p "$out"
out=$(cd "$out" && pwd)
archive="OpenCalculator-${version}.tar.gz"
git archive --format=tar --prefix="OpenCalculator-${version}/" HEAD | gzip -n > "$out/$archive"
checksum=$(sha256sum "$out/$archive" | cut -d ' ' -f1)
python3 - "$version" "$checksum" "$out/PKGBUILD" <<'PY'
import pathlib, re, sys
version, checksum, output = sys.argv[1:]
s = pathlib.Path('packaging/arch/PKGBUILD').read_text()
s = re.sub(r'^pkgver=.*$', f'pkgver={version}', s, flags=re.M)
s = re.sub(r'^source=.*$', 'source=("OpenCalculator-${pkgver}.tar.gz::https://github.com/Franek2009/OpenCalculator/releases/download/v${pkgver}/OpenCalculator-${pkgver}.tar.gz")', s, flags=re.M)
s = re.sub(r'^sha256sums=.*$', f"sha256sums=('{checksum}')", s, flags=re.M)
s = re.sub(r'^# Local pre-release recipe.*\n# verified SHA-256.*\n', '# Generated release recipe; SHA-256 verifies the accompanying source archive.\n', s)
pathlib.Path(output).write_text(s)
PY
