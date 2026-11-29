# Repository rename record

The repository was renamed from `Franek2009/Calculator` to
[Franek2009/OpenCalculator](https://github.com/Franek2009/OpenCalculator).
The local `origin` was updated. The old repository and v1.0.0 release URLs
returned HTTP 301 to their new locations, and Git access through both URLs
resolved to the same HEAD and v1.0.0 tag during verification. The existing
v1.0.0 release retained its three original assets and names.

Project URLs in the README, Arch recipe, generated release recipe and Windows
installer now use the new repository name. The workflow derives its GitHub
repository from `github.repository`. The stable application and installer IDs
remain `io.github.Franek2009.OpenCalculator`. Update any external references,
clones and future distribution manifests to the new URL. Redirects are not a
substitute for updating owned references and may cease if the old name is reused.
