# Calculator v1.1.0 — roadmap

Status: M0 accepted; M1 and M2 implemented and locally verified, with clean-chroot and package lifecycle verification pending. Names and Inno Setup accepted. No mathematical feature changes, automatic shortcut changes, single instance or AUR publication in v1.1.0.

## Baseline and naming proposal

- Display name: `Calculator`; Windows executable and existing portable archive layout: `Calculator.exe` / `bin/Calculator.exe`.
- Linux installed binary and Arch package: `franek-calculator`; desktop ID `io.github.Franek2009.Calculator.desktop`, icon name and target Wayland app ID `io.github.Franek2009.Calculator`. Verify actual Qt Wayland app ID and X11 WM_CLASS in M1 before documenting window rules. IDs are case-sensitive; confirm account ownership and permanence before committing.
- Preserve portable `bin/Calculator` and existing archive naming. Do not install or overwrite a generic `calculator` alias: existing `~/.local/bin/calculator` remains user's responsibility. Document changing the binding to the installed binary and removing the old copy only at the user's discretion.
- New installer candidate: `Calculator-v1.1.0-windows-x86_64-setup.exe`; keep current versioned Linux tar.gz and Windows zip names. Package name collision checks are point-in-time, not a reservation.

## M0 — preparation

- [x] Inspect Git state, origin and baseline build requirements.
- [x] Review naming, distribution and installer options; record decisions requiring approval.
- [x] Map repository and plan stages; preserve existing changes.
- [x] Complete baseline build and full tests; record exact outcome.

Acceptance: results and limitations reported; no application, installation, workflow or system configuration changes.

Baseline (2026-11-28): clean Release build with GCC 16.2.1, CMake 4.5.1, Qt 6.12.1 and Catch2 3.8.1 succeeded; CTest passed 112/112 (UI offscreen). System Catch2 was absent; built and installed into `/tmp/calculator-m0-deps` only. Build directory: `/tmp/calculator-m0-build`. Initial configure without this dependency failed as expected.

## M1 — Linux integration (depends on M0 decisions)

- [x] Establish approved identity, icon and consistent installed executable.
- [x] Install desktop entry and themed icon via CMake into standard directories; ensure system Qt and portable deployments remain distinct.
- [ ] Validate icon discovery and menu launch on additional desktops. Desktop validation, staged installation and Hyprland Wayland/XWayland identity were checked locally; removal via pacman is documented.
- [ ] Verify existing portable archive layout and launch remain compatible across release CI platforms.

Acceptance: application launches from menu on tested Linux desktops and packaging tests pass without modifying user configuration.

## M2 — Arch package (depends on M1)

- [ ] Replace the local-source PKGBUILD with tagged release URL and verified SHA-256 after tagging; it uses system `qt6-base` and `CALCULATOR_DEPLOY_QT=OFF`.
- [x] Declare build/test dependencies including Catch2 3; use `check()` for CTest, stage with `DESTDIR` under `/usr`, install MIT license in package-specific license directory.
- [ ] Build in clean Arch chroot; inspect files and dependencies; install, upgrade and remove with pacman and run app.
- [ ] Verify published tag/archive and checksum before each release; handle source archive availability at release time.

Acceptance: reproducible documented build procedure and successful package lifecycle; no AUR publication. Resolve source archive/tag release ordering before M5.

## M3 — Windows integration (depends on M0 identity; M1 icon assets)

- [x] Build per-user Inno Setup installer from staged Qt deployment; stable AppId, Start menu shortcut, icon and uninstall registration.
- [ ] Test lifecycle on Windows: CI exercises upgrade, reinstall, removal, app launch, preserved user files and paths with spaces. Downgrade is not blocked; files-in-use and non-admin interactive behavior remain manual checks. Portable ZIP is retained.
- [x] Include applicable licenses and notices, document unsigned binaries and distribution requirements.

Acceptance: clean non-admin install, launch, upgrade and uninstall on supported Windows; no user shortcut remapping.

## M4 — shortcuts and window management (depends on M1–M3)

- [x] Document manual assignment and removal for Hyprland, KDE Plasma, GNOME, Xfce and Windows, including conflicts, reversal and evidence level. Other desktops remain untested.
- [x] Test Hyprland 0.57.2 floating and centered rule in an isolated session on a virtual 1920×1080 monitor; document syntax, reversal and small-monitor limitation.
- [x] Single-instance behavior is deferred beyond v1.1.0.

Acceptance: instructions tested on identified versions, no configuration edited by installer or app; limitations explicitly documented.

## M5 — CI/CD and distribution (depends on M1–M4)

- [ ] Confirm CI passes install staging, mandatory desktop validation, disposable Arch container build and package lifecycle, and expanded Windows installer checks; keep core/UI and portable smoke checks.
- [ ] Verify assembled release artifacts and checksums in CI, retain Qt corresponding sources and notices, and test clean-host launches and upgrade paths.
- [ ] Verify the non-publishing release assembly workflow in CI and document manual checks that hosted CI cannot cover.

Acceptance: all automated checks pass and remaining platform tests have recorded results; portable outputs stay compatible.

## M6 — v1.1.0 release (depends on M5 and explicit release authorization)

- [ ] Review release notes, versions, checksums, licenses, test matrix and approved scope.
- [ ] Tag and publish only after authorization; verify downloadable artifacts and document rollback.

Acceptance: release assets and notes match tested artifacts; publication is a separate authorized action.

## Decisions and risks

- Accepted names do not replace the existing `calculator` command. Qt window identity was observed as `io.github.Franek2009.Calculator` on Wayland and `franek-calculator` on XWayland.
- Inno Setup accepted; CI uses the Windows 2022 runner compiler, and the precise compiler version and Windows support baseline remain to be pinned in M5.
- Single-instance behavior is deferred beyond v1.1.0. Wayland focus is compositor-controlled.
- Test on real target desktops and Windows; CI offscreen tests cannot prove physical key handling or focus behavior. Unavailable machines must be reported, not assumed passing.
- CI creates a source archive directly from the release commit, then generates a separate PKGBUILD containing its SHA-256; the recipe is outside the source archive, avoiding a self-referential checksum. A tag push still publishes; `workflow_dispatch` only assembles artifacts.

## Windows installer comparison

| Technology | Per-user and lifecycle | CI and trade-offs |
| --- | --- | --- |
| Inno Setup | `PrivilegesRequired=lowest` avoids elevation; stable AppId and uninstall log support upgrade/removal. Explicitly test stale files and downgrade handling. | Script compiler and silent install/uninstall suit Windows CI; small authoring footprint. Recommended for this project. |
| WiX / MSI | Supports per-user MSI and major upgrades with Windows Installer registration and rollback; requires disciplined version, component and upgrade GUID management. | CLI build and `msiexec` automation fit CI; more authoring complexity, but appropriate if enterprise MSI deployment becomes a requirement. |
| NSIS | Supports per-user paths and uninstallers; update, removal and registry behavior require explicit script design. | CLI compiler and silent modes fit CI; flexible but more lifecycle logic to maintain. |

References: [Inno privilege mode](https://jrsoftware.org/inno-setup/documentation/topic_setup_privilegesrequired.htm), [Inno update FAQ](https://jrsoftware.org/inno-setup/faq), [WiX package scope](https://docs.firegiant.com/wix/schema/wxs/packagescopetype/), [WiX upgrade](https://docs.firegiant.com/wix/tutorial/sprint1/spike-explore-package/), [NSIS multi-user](https://nsis.sourceforge.io/Docs/MultiUser/Readme.html), [NSIS CLI](https://nsis.sourceforge.io/Docs/Chapter3.html).

### M1/M2 local verification (2026-11-28)

- Release system build and CTest: 113/113 passed, including staged installation and desktop metadata validation. Native Wayland app ID and XWayland class observed under Hyprland 0.57.2 as above.
- Local source archive built with makepkg; package file list and dependency `qt6-base` inspected, and CTest passed 113/113. Dependency checks were bypassed because Catch2 3 was built in `/tmp`, so this is not a clean-chroot dependency verification. A deliberately incorrect checksum was rejected.
- Default non-deployed installation retains `bin/Calculator`. Qt deployment with system Arch Qt 6.12.1 fails in Qt's deploy script when setting RPATH on `libqavif6.so`; the identical failure reproduces on unchanged M0. Existing release CI uses Ubuntu 24.04 and Qt 6.8.3; its portable deployment remains to be verified there.
- Actual menu discovery, physical key, rule behavior, clean Arch chroot and pacman install/upgrade/removal remain manual verification items; no host configuration or installed packages were modified.

### Release preparation without publication

`Package` builds and checks assets on pull requests and manual dispatch; download
`Calculator-release-assets` from the run to inspect the exact artifact layout and
verify `sha256sum -c SHA256SUMS`. Dispatching on a tag does not publish. A **push**
of `v*` still publishes after all jobs pass: do not push a release tag until M6
is authorized. On a tag, the source archive is made from that commit, a separate
PKGBUILD is generated with its checksum and release-asset URL, and both are
included in the release. The source archive contains the repository's local
pre-release recipe, not the generated recipe. The generated recipe is never
committed into the source archive, so no commit hashes its own archive.

Before release manually test Windows 10/11 standard-user installation, upgrade,
locked-file behavior and uninstall; physical keys and conflict handling in each
target desktop; Hyprland on real monitors and small displays; clean-host portable
archives and a release-asset PKGBUILD download. CI and documentation-based
instructions do not prove these scenarios.
