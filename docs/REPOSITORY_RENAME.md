# Repository rename preparation

The current remote remains `Franek2009/Calculator`. GitHub's authenticated API
returned 404 for `Franek2009/OpenCalculator` on 2026-11-28; this is not a name
reservation and a private repository may be invisible. Check availability again
in the account before renaming.

References that must be reviewed after an authorized rename:

- `README.md`: historical v1.0.0 release link; keep it working and verify redirect.
- `packaging/arch/PKGBUILD`: project URL.
- `scripts/prepare-arch-source.sh`: generated release asset URL.
- `packaging/windows/calculator.iss`: publisher URL.
- GitHub remote `origin`, release links and external distribution manifests.
- `.github/workflows/package.yml` uses `github.repository` dynamically.

After authorization: rename on GitHub, verify historical tags/releases and
redirects, update the remote and references in a separate change, and test
source downloads and release staging. Keep stable desktop and installer IDs.
