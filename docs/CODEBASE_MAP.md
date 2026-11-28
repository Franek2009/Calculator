# Open Calculator codebase map

- `src/main.cpp`: Qt application entry point, desktop identity and resource-backed icon.
- `src/ui/`: Qt Widgets calculator interface, session state, and centralized appearance palette/style handling.
- `src/core/math/`: Qt-independent lexer, parser, evaluator and operations.
- `tests/`: core, Qt UI and Linux installation and Windows installer lifecycle integration tests.
- `assets/`: original user-provided logo files; `packaging/linux/`: desktop entry and derived icon; `packaging/arch/`: local pre-release PKGBUILD; `packaging/windows/`: Inno Setup script and icon.
- `scripts/`: release source/PKGBUILD generation and disposable Arch package lifecycle checks.
- `docs/ROADMAP.md`: v1.1.0 milestones and acceptance criteria; `docs/SHORTCUTS.md`: manual desktop setup; `docs/screenshots/`: UI captures.
- `CMakeLists.txt`: build, tests, installation and optional Qt deployment.
- `.github/workflows/`: CI and release packaging for Linux and Windows.
- `third_party/`: dependency licenses and notices included in releases.
- `VERSION`: authoritative product version. `README.md`: build, release and usage instructions.
- `third_party/solar/`: attribution and CC BY 4.0 license for the logo.
