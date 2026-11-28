# Codebase map

- `src/main.cpp`: Qt application entry point.
- `src/ui/`: Qt Widgets calculator interface and session state.
- `src/core/math/`: Qt-independent lexer, parser, evaluator and operations.
- `tests/`: core, Qt UI and Linux installation and Windows installer lifecycle integration tests.
- `packaging/linux/`: desktop entry and scalable icon; `packaging/arch/`: local pre-release PKGBUILD; `packaging/windows/`: Inno Setup script and icon.
- `scripts/`: release source/PKGBUILD generation and disposable Arch package lifecycle checks.
- `docs/ROADMAP.md`: v1.1.0 milestones and acceptance criteria; `docs/SHORTCUTS.md`: manual desktop setup.
- `CMakeLists.txt`: build, tests, installation and optional Qt deployment.
- `.github/workflows/`: CI and release packaging for Linux and Windows.
- `third_party/`: dependency licenses and notices included in releases.
- `README.md`: build, release and usage instructions.
