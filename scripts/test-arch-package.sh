#!/usr/bin/env bash
# Run as root in a disposable archlinux container with /work mounted read-write.
set -euo pipefail
pacman -Syu --noconfirm --needed base-devel cmake ninja qt6-base catch2 desktop-file-utils
useradd -m builder
chown -R builder:builder /work
cd /work
runuser -u builder -- makepkg --noconfirm
pkg=$(find /work -maxdepth 1 -name 'franek-calculator-1.1.0-1-*.pkg.tar.zst' ! -name '*-debug-*' -print -quit)
test -n "$pkg"
pacman -U --noconfirm "$pkg"
test -x /usr/bin/franek-calculator
desktop-file-validate /usr/share/applications/io.github.Franek2009.Calculator.desktop
set +e
QT_QPA_PLATFORM=offscreen timeout 3s /usr/bin/franek-calculator >/tmp/calculator-smoke.log 2>&1
status=$?
set -e
[ "$status" -eq 124 ] || { cat /tmp/calculator-smoke.log; exit 1; }
sed -i 's/^pkgrel=1$/pkgrel=2/' PKGBUILD
runuser -u builder -- makepkg --noconfirm --noextract
upgrade=$(find /work -maxdepth 1 -name 'franek-calculator-1.1.0-2-*.pkg.tar.zst' ! -name '*-debug-*' -print -quit)
test -n "$upgrade"
pacman -U --noconfirm "$upgrade"
[ "$(pacman -Q franek-calculator)" = 'franek-calculator 1.1.0-2' ]
pacman -R --noconfirm franek-calculator
! pacman -Q franek-calculator
! test -e /usr/bin/franek-calculator
! test -e /usr/share/applications/io.github.Franek2009.Calculator.desktop
! test -e /usr/share/icons/hicolor/scalable/apps/io.github.Franek2009.Calculator.svg
