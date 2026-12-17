# ralna-ci

Shared GitHub Actions workflows for the [ralna](https://github.com/ralna) packages: GALAHAD, CUTEst, SIFDecode, SPRAL, libHSL, …

Each of these repositories used to carry its own copy of the same CI. The release workflow of CUTEst, SIFDecode and SPRAL, for example, differs only in the package name. With ralna-ci each repository keeps a short *caller* file. The steps themselves live here, so a fix or an action upgrade lands everywhere at once.

> **Status: prototype.** This lives at `tschm/ralna-ci` until the ralna maintainers decide whether to move it to `ralna/ci`. Moving it changes only the `uses:` lines of the callers.

## Workflows

| Workflow | What it does | Used by |
|---|---|---|
| [`release-binarybuilder.yml`](.github/workflows/release-binarybuilder.yml) | Builds the package with BinaryBuilder.jl for every platform, packages the binaries and publishes the GitHub release | GALAHAD, CUTEst, SIFDecode, SPRAL |
| [`meson.yml`](.github/workflows/meson.yml) | Meson setup/compile/install/test on a matrix of runners and Fortran compilers | SIFDecode, libHSL (others once their dependency steps move into a `deps-script`) |
| [`archdefs.yml`](.github/workflows/archdefs.yml) | Builds with the legacy ARCHDefs `install_<package>` scripts and runs a test command | CUTEst, SIFDecode |
| [`sync.yml`](.github/workflows/sync.yml) | Copies shared templates (Dependabot) into a repository and moves its pins to the latest ralna-ci release, through a pull request | all |

Each workflow documents its inputs at the top of the file. `templates/callers/` has a ready-made caller for each one.

### Release

```yaml
on:
  push:
    tags: ['v*']
permissions:
  contents: read
jobs:
  release:
    uses: tschm/ralna-ci/.github/workflows/release-binarybuilder.yml@v1
    permissions:
      contents: write
    with:
      package: GALAHAD
      env-prefix: GALAHAD
      build-scripts: '["build_tarballs_int32.jl", "build_tarballs_int64.jl"]'
```

The repository's existing `.github/julia/build_tarballs*.jl` and `generate_binaries.jl` keep working unchanged. The workflow sets `<env-prefix>_RELEASE`, `_COMMIT` and `_URL`, as the old workflows did. It also checks that every platform produced its `<package>_binaries.<tag>.<platform>` archive before it creates the release. The asset names are the same as before.

### Meson

`matrix` is JSON. Project-specific work goes into scripts of the calling repository: `env-script` sets variables and `deps-script` installs dependencies. On Windows, gcc 15 comes from the msvcrt MinGW build, because the UCRT libgfortran can crash in formatted I/O ([GCC bug 128183](https://gcc.gnu.org/bugzilla/show_bug.cgi?id=128183)). GALAHAD found and fixed that once, and every caller gets the fix.

## Adopting

1. Copy the callers you need from `templates/callers/` into `.github/workflows/` and fill in the placeholders.
2. Copy `templates/ralna-ci.yml` to `.github/ralna-ci.yml` and the sync caller to `.github/workflows/ralna-ci-sync.yml`.
3. Under *Settings › Actions › General*, allow GitHub Actions to create pull requests (for the sync).
4. Optional: add a `RALNA_CI_TOKEN` secret with the `workflow` scope. Without it, `GITHUB_TOKEN` can't change files in `.github/workflows`, so the sync only updates the other templates.

## Versioning

Releases are tagged `vX.Y.Z`, and `v1` moves along with the latest `v1.x.y`. Callers can pin `@v1` to get fixes automatically. They can instead pin an exact release; then the weekly sync (or Dependabot) opens a PR for each new one.

## Testing

[`self-test.yml`](.github/workflows/self-test.yml) runs on every push and pull request:
- actionlint;
- the Meson workflow on [`fixtures/hello-fortran`](fixtures/hello-fortran) on Linux (x64 and arm64), macOS and Windows;
- on pushes to `main`, a release dry run (`publish: false`) of the fixture with BinaryBuilder.
