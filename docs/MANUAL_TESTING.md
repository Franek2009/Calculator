# Manual testing of CI artifacts

Download `OpenCalculator-release-assets` from the Package run linked in the PR's
checks. These are test builds, not a published release. Extract the artifact and
verify `sha256sum -c SHA256SUMS` on Arch, or `Get-FileHash -Algorithm SHA256`
for each file against `SHA256SUMS` in PowerShell on Windows. Review before
installing; the installer is unsigned. Test in a disposable account or VM where
possible.

## Arch Linux

Install base-devel, cmake, ninja, qt6-base and catch2 only with your consent.
From the extracted artifact directory, build and inspect the main package:

```sh
makepkg -s
pacman -Qlp ./open-calculator-1.1.0-1-x86_64.pkg.tar.zst
sudo pacman -U ./open-calculator-1.1.0-1-x86_64.pkg.tar.zst
open-calculator
```

Check logo, menu entry, calculations, keyboard input and shortcuts from
`SHORTCUTS.md`. Then remove with `sudo pacman -R open-calculator`. Confirm with
`pacman -Q open-calculator` (should report not installed) and verify the menu
entry and executable are gone. Existing `~/.local/bin/calculator` is untouched.

## Windows 11

Run `OpenCalculator-v1.1.0-windows-x86_64-setup.exe` from the extracted artifact,
review SmartScreen, install for your user, and launch Open Calculator from
Start. Check icon, calculations, shortcuts and upgrade/reinstall. Uninstall
through Settings → Apps → Installed apps and confirm the shortcut and installed
program files disappear. Test the portable ZIP separately by extracting it and
running `bin\OpenCalculator.exe`. Preserve any personal files during removal.
See `SHORTCUTS.md` for optional keyboard configuration and how to undo it.
