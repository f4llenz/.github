# f4llenz/.github

Shared automation for the Laravel Go and Laravel Rust packages.

| File | Used by |
|---|---|
| `renovate-config.json` | Each package's `renovate.json`: `{ "extends": ["github>f4llenz/.github:renovate-config"] }` |
| `.github/workflows/go-package.yml` | Go packages' CI: `uses: f4llenz/.github/.github/workflows/go-package.yml@main` |
| `.github/workflows/rust-package.yml` | Rust packages' CI: `uses: f4llenz/.github/.github/workflows/rust-package.yml@main` |
| `.github/workflows/package-release.yml` | Each package's `release.yml`, on a `v*` tag |
| `.github/workflows/framework-canary.yml` | Nightly: every package against framework `0.x` head |

## New package

1. Create the repository from `laravel-go-package-template` or `laravel-rust-package-template`.
2. Add it to the matrix in `framework-canary.yml`.
3. Run `bin/package-settings.sh f4llenz/<repo>` from this repository: security, auto-merge,
   CodeQL, immutable releases, `main` protection and the release-tag ruleset.
4. Rust: after the first `cargo publish`, add a Trusted Publisher on crates.io (repository
   `f4llenz/<repo>`, workflow `release.yml`).

## Release

Add the version's section to `CHANGELOG.md` (Rust: and bump `Cargo.toml`), commit, then push a
`vX.Y.Z` tag. The release workflow checks the tag, publishes the crate when crates.io does not
have it yet, asks the Go proxy for a Go tag, and creates the GitHub release from the CHANGELOG
section when it does not exist yet.
