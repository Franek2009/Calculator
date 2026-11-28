#!/usr/bin/env bash
# Run as root in a disposable archlinux container with /work mounted read-write.
set -euo pipefail
pacman -Syu --noconfirm --needed base-devel cmake ninja qt6-base catch2 desktop-file-utils
useradd -m builder
chown -R builder:builder /work
cd /work
version=$(sed -n 's/^pkgver=//p' PKGBUILD)
runuser -u builder -- makepkg --noconfirm
pkg=$(find /work -maxdepth 1 -name "open-calculator-${version}-1-*.pkg.tar.zst" ! -name '*-debug-*' -print -quit)
test -n "$pkg"
pacman -U --noconfirm "$pkg"
test -x /usr/bin/open-calculator
desktop-file-validate /usr/share/applications/io.github.Franek2009.OpenCalculator.desktop
test -f /usr/share/licenses/open-calculator/solar-NOTICE.md
test -f /usr/share/licenses/open-calculator/CC-BY-4.0.txt
set +e
QT_QPA_PLATFORM=offscreen timeout 3s /usr/bin/open-calculator >/tmp/calculator-smoke.log 2>&1
status=$?
set -e
[ "$status" -eq 124 ] || { cat /tmp/calculator-smoke.log; exit 1; }
sed -i 's/^pkgrel=1$/pkgrel=2/' PKGBUILD
runuser -u builder -- makepkg --noconfirm --noextract
upgrade=$(find /work -maxdepth 1 -name "open-calculator-${version}-2-*.pkg.tar.zst" ! -name '*-debug-*' -print -quit)
test -n "$upgrade"
pacman -U --noconfirm "$upgrade"
[ "$(pacman -Q open-calculator)" = "open-calculator ${version}-2" ]
pacman -R --noconfirm open-calculator
if pacman -Q open-calculator >/dev/null 2>&1; then
  echo 'Package remains installed' >&2; exit 1
fi
for path in /usr/bin/open-calculator /usr/share/applications/io.github.Franek2009.OpenCalculator.desktop /usr/share/icons/hicolor/scalable/apps/io.github.Franek2009.OpenCalculator.svg; do
  if test -e "$path"; then echo "File remains after uninstall: $path" >&2; exit 1; fi
done
