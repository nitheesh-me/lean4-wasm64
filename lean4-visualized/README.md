# Lean for the browser, as used by lean4-visualized

This branch is [FawadHa1der/lean4](https://github.com/FawadHa1der/lean4) (branch `qed64-wasm64`), which
is the official Lean 4 with changes that let it run as 64-bit WebAssembly, plus:

- the official release v4.37.1,
- inputs of the build pinned by checksum or commit, and the compiler driver taken from our fork,
- one workflow, `.github/workflows/browser-build.yml`, started only by hand. All other workflows are
  removed here.

The branch `qed64-wasm64` is kept exactly as its author publishes it. The kernel (`src/kernel`) is the
official one, unchanged.

`compare/` holds Lean files that the workflow runs twice, with the official Lean and with this build.
The release carries both outputs.
