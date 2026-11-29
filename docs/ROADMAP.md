# Open Calculator roadmap

## v1.1.0 — system integration and rebranding

- [x] M0: baseline tests and architecture preparation.
- [x] M1–M2: Linux desktop integration and Arch source recipe. Earlier Calculator
  names and v1.0.0 artifacts remain historical, not aliases for this release.
- [x] M3: per-user Inno Setup installer and portable ZIP. CI exercises install,
  upgrade, reinstall, launch with an isolated PATH, files in use, and uninstall.
- [x] M4: manual shortcut instructions. The previous branding's Hyprland rule was
  verified on a virtual 1920×1080 monitor; new window identifiers were checked
  independently. Other environments need manual tests.
- [x] M5: release assembly dry run, SHA-256 manifest, Arch container build and
  package lifecycle tests. A tag push still publishes; do not create/push a
  release tag before release authorization.
- [ ] M5.5: confirm rebranding checks, desktop/menu icons and Windows installer
  on real systems, and review attribution and versioned artifacts.
- [ ] M5.6: review refreshed Qt Widgets interface and verify appearance/accessibility on Windows and Linux.
- [ ] M6: approve release, create tag and publish after all manual checks.

Light/dark/system and six palette choices are saved using QSettings; history remains session-only.

Single-instance mode, automatic shortcut configuration and mathematical features
are outside v1.1.0. Existing `~/.local/bin/calculator` is never modified.

## Release assembly

`VERSION` is the authoritative application version; build and staging use it,
and a release tag must match `v` followed by that version. The package workflow
assembles release artifacts on pull requests and manual dispatch without
publishing. Download the `OpenCalculator-release-assets` artifact and run
`sha256sum -c SHA256SUMS`. A push of a matching `v*` tag publishes only after
all required jobs succeed. Dispatching a workflow on a tag does not publish.

The source archive is generated from the exact checked-out release commit. Its
SHA-256 is inserted into a separately generated PKGBUILD pointing at the release
asset; that generated recipe is not inside the source archive. Thus no commit
needs to contain a checksum of its own archive. The repository PKGBUILD is a
local-source development recipe, and `scripts/prepare-arch-source.sh` produces
the release recipe. Verify the tag, its assets and checksums before distribution.

Target Windows platforms are x86-64 Windows 10 1809+ and Windows 11, matching
Qt 6.8 documentation; CI uses Windows Server 2022, so desktop compatibility is
not yet a tested claim. Inno Setup 6.7.3 is pinned with SHA-256. Linux portable
builds target Ubuntu 24.04. Qt 6.8.3 source archives and licenses remain bundled
as separate release assets and notices. Installer binaries are not signed.

## Pre-release manual checklist

- [ ] Test Windows 10 and 11 under a standard account: install, upgrade, open,
  icon/Start menu, locked files and uninstall; check portable ZIP on a clean host.
- [ ] Test Linux menu/icon, Wayland and XWayland, and portable archive on a clean
  compatible machine. Test actual physical keys and conflict handling for each
  desktop in `SHORTCUTS.md`; verify Hyprland centering on real/small monitors.
- [ ] Verify final tag/commit, artifact names, checksums, packaged logo notices,
  Qt corresponding sources, changelog, and generated Arch PKGBUILD download.
- [ ] Obtain release authorization before pushing any `v*` tag.

## After v1.1.0: distribution and design

- **D1 AUR:** check name availability, generate and review `.SRCINFO`, verify
  source checksums and clean builds, and agree on ownership before publishing.
- **D2 WinGet:** verify publisher identity, package identifiers and manifest
  validation, installer URLs/checksums and update ownership before submitting.
- **D3 Microsoft Store:** first verify developer account requirements, MSIX
  packaging, signing, store policies and Qt LGPL/source obligations. No store
  compatibility or approval is assumed.
- **D4 optional Flathub:** evaluate a Flatpak manifest, sandbox permissions,
  runtime/Qt licensing, application ID and submission/maintenance requirements.
- **Future UI/UX:** assess accessibility, layout and user feedback separately;
  this rebrand does not change the calculator's interaction or math engine.

## Repository rename plan

The GitHub repository remains `Franek2009/Calculator`. In a separately authorized
change: check target name availability and dependencies, rename in GitHub, verify
redirects and historical v1.0.0 release links, update remote URLs, documentation,
PKGBUILD source URL, CI/release tooling, badges and any distribution manifests,
then test clone, archive downloads and releases. Keep stable application and
installer IDs `io.github.Franek2009.OpenCalculator`; a repository rename alone
does not require changing them. Coordinate any third-party references and do not
rename before verifying redirects and maintenance access.
