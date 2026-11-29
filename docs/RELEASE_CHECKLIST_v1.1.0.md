# v1.1.0 release checklist — not yet released

## Completed evidence

- [x] PR #5 UI review approved; user reports successful build, install and launch
  on physical Arch Linux. No broader manual coverage is inferred from that report.
- [x] Repository renamed; prior v1.0.0 tag, release assets and redirects checked.

## Before authorization

- [ ] Confirm CI and Package on the exact intended main commit, including Arch,
  Windows, Qt sources and non-publishing release assembly.
- [ ] Review draft `RELEASE_NOTES_v1.1.0.md`, version, supported platforms,
  artifact names and checksums, logo attribution and Qt corresponding sources.
- [ ] Manually test Windows 11 under a standard user: install, Start menu/icon,
  calculations and shortcuts, appearance persistence, upgrade/reinstall, running
  application during upgrade, uninstall, preserved personal files, and ZIP.
- [ ] Test Windows 10 and unverified Linux desktops, physical key conflicts,
  real-monitor scaling and system-theme changes, or explicitly document gaps.
- [ ] Validate the generated release PKGBUILD against its source artifact and
  repeat clean-host checks with final assets. Review unsigned Windows warning.
- [ ] Obtain explicit authorization to create and push tag `v1.1.0`. A matching
  tag push triggers automatic publication; manual workflow dispatch does not.
- [ ] After authorized publication, verify assets, checksums, notes and download
  paths; retain the original v1.0.0 release.
