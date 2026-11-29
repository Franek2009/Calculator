# Open Calculator v1.1.0 — draft release notes

Open Calculator v1.1.0 brings a refreshed Qt Widgets interface and system
integration to the existing scientific calculator. It preserves the calculation
engine and session-only history and `Ans` behavior.

- A compact interface separates the editable expression from the result; the
  scientific keypad and optional history panel remain available.
- Choose Light, Dark or System and six color palettes. Appearance preferences
  persist between sessions; calculation history does not.
- Linux desktop integration supplies a menu entry, icon and `open-calculator`
  executable. An Arch PKGBUILD uses system Qt.
- Windows offers a per-user installer and Start menu shortcut alongside the
  existing portable ZIP. Linux portable archives remain available.
- Documentation covers reversible manual keyboard shortcuts and window rules.
  No shortcut is configured automatically and each launch opens a new instance.

Linux portable binaries target compatible Ubuntu 24.04 x86-64 systems. Windows
builds target x86-64 Windows 10 1809+ and Windows 11; manual Windows desktop
verification is still required. Windows binaries are unsigned. The original
Calculator v1.0.0 remains available with its original artifact names.

Application source is MIT licensed. The Solar Icons / 480 Design logo has
separate CC BY 4.0 attribution and license notices. Distributed Qt binaries
include applicable notices and corresponding-source archives.
