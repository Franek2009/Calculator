# Open Calculator

![Open Calculator logo](docs/logo.png)

Open Calculator is an open-source scientific desktop calculator for Linux and
Windows. Built with C++20 and Qt 6 Widgets, it offers a keyboard-friendly
interface and a small, testable expression engine. The project welcomes bug
reports, documentation improvements, tests, and code contributions.

![Open Calculator — light basic view](docs/screenshots/basic-light.png)

[Dark basic](docs/screenshots/basic-dark.png) · [Scientific light](docs/screenshots/scientific-light.png) ·
[Scientific dark](docs/screenshots/scientific-dark.png) · [History](docs/screenshots/history-light.png) ·
[Appearance](docs/screenshots/appearance-light.png) · [All 12 palettes](docs/screenshots/palettes.png) ·
[Scientific view with history](docs/screenshots/scientific-history-dark.png)

## Features

- Arithmetic, exponentiation, parentheses, unary negation, factorial and percentage.
- `sqrt`, trigonometric and inverse-trigonometric functions, `abs`, `ln`,
  `log10`, arbitrary-base `log`, and constants `pi` and `e`.
- Radian and degree modes, previous-result reuse with `Ans`, and session history.
- Basic and Functions views, keyboard entry, and position-aware error messages.

History and `Ans` last only for the current session. Multiplication is explicit:
write `2*pi`, not `2pi`. Percentage means division by 100: `200+10%` is `200.1`.

## Architecture

Expressions flow through a Qt-independent `Lexer → Parser → AST → Evaluator` pipeline. The Qt Widgets interface manages the current session, history and `Ans`.

## Appearance

Use **Appearance** to select Light, Dark or System and one of six color palettes.
Changes apply immediately and are saved for the current user. Restore defaults
returns to System and Braun Classic. Calculation history remains session-only.

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| Enter | Calculate |
| Escape or Ctrl+L | Clear expression |
| Ctrl+H | Toggle history |
| Ctrl+Shift+H | Clear history |

## Build and test

Requirements: CMake 3.21+, a C++20 compiler, Qt 6 Widgets, and, for tests,
Qt 6 Test and Catch2 3. Dependencies must be discoverable by CMake.

```sh
cmake -S . -B build
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

Run `build/open-calculator` on Linux or `build/Release/OpenCalculator.exe`
with a multi-configuration Windows generator. Test UI uses Qt offscreen.

## Installation and releases

The v1.1.0 packaging is being prepared; do not assume an installer or package
is published until the release exists. Historical [Calculator v1.0.0](https://github.com/Franek2009/OpenCalculator/releases/tag/v1.0.0)
remains available under its original name and layout.

### Linux

A system build uses `-DCALCULATOR_SYSTEM_INTEGRATION=ON` and system Qt; it
installs `open-calculator`, an application-menu entry and icon. For a managed
installation/removal on Arch, use the generated release PKGBUILD and source
archive; until release, `packaging/arch/PKGBUILD` accepts a locally created
archive and verified checksum. See [release preparation](docs/ROADMAP.md).
A portable Linux archive uses `bin/open-calculator` and includes Qt, but targets
Ubuntu 24.04 compatible x86-64 systems rather than every Linux distribution.

Build a local package from a clean committed checkout (requires Arch build tools,
CMake, Ninja, Qt 6 and Catch2 3). Review dependencies before `makepkg -s`, which
may request system installation:

```sh
mkdir -p /tmp/open-calculator-pkg
cp packaging/arch/PKGBUILD /tmp/open-calculator-pkg/
version=$(cat VERSION)
git archive --format=tar.gz --prefix="OpenCalculator-${version}/" HEAD > "/tmp/open-calculator-pkg/OpenCalculator-${version}.tar.gz"
cd /tmp/open-calculator-pkg
export CALCULATOR_SOURCE_ARCHIVE="OpenCalculator-${version}.tar.gz"
export CALCULATOR_SOURCE_SHA256=$(sha256sum "$CALCULATOR_SOURCE_ARCHIVE" | cut -d ' ' -f1)
makepkg -s
```

A checksum computed from a local archive checks integrity, not authenticity. For
a release, verify the published checksum and use the release's generated PKGBUILD.

Arch package lifecycle after building the package (replace the version only if
building a different release):

```sh
sudo pacman -U ./open-calculator-1.1.0-1-x86_64.pkg.tar.zst  # install or update
sudo pacman -R open-calculator                  # remove
```

Check the exact filename before installation. No installation method changes
keyboard shortcuts or existing `~/.local/bin/calculator`.

### Windows

Target platforms are Windows 10 x86-64 (1809 or newer) and Windows 11 x86-64,
following [Qt 6.8 support](https://doc.qt.io/qt-6.8/windows.html); CI runs on
Windows Server 2022. The per-user installer adds a Start menu shortcut and can
be updated by installing a newer version. Remove it through Settings → Apps →
Installed apps → Open Calculator. Downgrades are not blocked. The portable ZIP
runs as `bin/OpenCalculator.exe`. Binaries are unsigned and may trigger
SmartScreen. A prior unreleased Calculator installer uses a different app ID;
uninstall it separately if you tested it.

Manual, reversible keyboard and window configuration for Hyprland, Plasma,
GNOME, Xfce and Windows is in [the shortcut guide](docs/SHORTCUTS.md).

## Contributing and license

Open an issue to discuss a bug or proposed change, or submit a pull request with
focused tests. The mathematical core is separate from the Qt interface; run the
full CTest suite before submitting changes.

The application source is licensed under [MIT](LICENSE). The logo is adapted
from Solar Icons / 480 Design and is licensed separately under CC BY 4.0; see
[attribution and modifications](third_party/solar/NOTICE.md) and the
[license text](third_party/solar/CC-BY-4.0.txt). Distributed packages include
these notices and applicable third-party Qt notices and corresponding sources.
