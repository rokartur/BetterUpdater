# BetterUpdater

A self-contained, Sparkle-free macOS auto-updater built on the GitHub Releases API, with a signed
repo-identity manifest that cryptographically proves an update came from the repo it claims to. See
`README.md` for full usage and architecture.

This file documents the **release & changelog process** for agents working in this repo. It mirrors
the canonical `Better*` process (reference package: `BetterSettings`).

## Releases & changelogs

Releases are cut **manually** with the `gh` CLI — there is no CI release workflow and no
`CHANGELOG.md` file in the repo. The changelog *is* the GitHub Release body.

### Versioning
SemVer `MAJOR.MINOR.PATCH`. Tags are the bare version with no prefix (e.g. `0.2.1`); the release
title is the same bare version.
- `MAJOR` — source-breaking API change.
- `MINOR` — new backward-compatible API or feature.
- `PATCH` — bug fix, performance, or internal change with no API change.

### Cutting a release
1. Land all changes on `main`; one tag = one coherent unit of work.
2. Tag and push:
   ```bash
   git tag <version> && git push origin <version>
   ```
3. Publish the release with the changelog as its body:
   ```bash
   gh release create <version> -R rokartur/BetterUpdater --title "<version>" --notes-file notes.md --verify-tag
   ```
   Add `--prerelease` for any prerelease (`-beta.N`) tag.

### Changelog format (the release body)
Write it the way `BetterSettings` releases read — concrete and technical, never generic filler:

- **First line** is `## <headline>` — one specific sentence on what the release delivers.
- Optionally one line of prose context after it.
- Group entries under only the sections that apply (omit the rest):
  - `### Added` — new public API / features
  - `### Changed` — behavior or API changes
  - `### Fixed` — bug fixes
  - `### Performance` — speed / memory wins (say if behavior is unchanged)
  - `### Removed` — deleted API
- Every bullet names the **real symbols** that changed in `backticks` (types, methods, flags) and
  states the behavior — derived from the actual diff, never invented. A one-fix release can be the
  headline plus a single bullet; don't pad.
- End any release that has a predecessor with a compare footer (blank line before it):
  ```
  **Full changelog:** https://github.com/rokartur/BetterUpdater/compare/<prev>...<version>
  ```
  The first release in a series omits the footer.

Regenerate a body from history with `git log --no-merges <prev>..<version>` and
`git diff --stat <prev>..<version>`, then write it in the format above.
