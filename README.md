# bazel-buildbuddy-starter

A minimal Bazel + `uv` + BuildBuddy Python setup, ported from the
`core` monorepo so you can see the wiring without the rest of the
weight (no lint aspects, no GPU, no Pulumi — just a `py_library`, a
`py_binary`, and a `py_test` that runs on BuildBuddy's remote
executors).

## What's in the box

| File | Role |
| --- | --- |
| `MODULE.bazel` | Bzlmod deps — `rules_python`, `aspect_rules_py`, `toolchains_buildbuddy`. Registers the hermetic Python 3.12 toolchain, the `uv` toolchain, and the `@pypi` hub that maps `pyproject.toml` + `uv.lock` into Bazel labels. |
| `pyproject.toml` + `uv.lock` | Single source of truth for third-party Python deps. `uv lock` regenerates the lockfile; Bazel reads the lockfile directly (no `.venv/` involved). |
| `.bazelrc` | Defaults every build/test/run to BuildBuddy's Linux x86_64 RBE. Includes `--config=local-mac` / `--config=local-linux` opt-outs and a `--config=remote-ci` variant for CI. |
| `tools/setup/buildbuddy_auth.sh` | Interactive script that prompts (no echo) for a personal API key and writes `.buildbuddy.auth.bazelrc` with mode 600. The `.bazelrc` `try-import`s that file. |
| `buildbuddy.yaml` | BuildBuddy Workflows config — runs `bazel build` and `bazel test` on push/PR to `main`. |
| `hello/` | `py_library` + `py_binary` + `py_test` that import `httpx` from `@pypi`, proving the third-party hub resolves end-to-end. |

## First-time setup

You need [Bazelisk](https://github.com/bazelbuild/bazelisk) (so the
right Bazel version is picked automatically) and
[`uv`](https://github.com/astral-sh/uv) (only for editing
`pyproject.toml` — Bazel doesn't need it on `$PATH`). On macOS:

```bash
brew install bazelisk uv
```

Then, from the repo root:

```bash
# 1. Create a personal API key at
#    https://app.buildbuddy.io/settings/personal/api-keys
#    Scope: CAS-only. Personal keys should NOT have action-cache write
#    permission — only CI is trusted to populate it.
#
# 2. Paste it into the prompt:
./tools/setup/buildbuddy_auth.sh
```

## Run it

```bash
# Build everything — actions execute on BuildBuddy.
bazel build //...

# Run the test — pytest under py_test.
bazel test //hello:greet_test

# Run the binary — output is materialized locally
# (`--remote_download_toplevel`).
bazel run //hello:greet -- "jonas"
```

The BuildBuddy invocation URL is printed on every command; open it to
see the action graph, cache hits, logs, and timing.

### Local fallback

If BuildBuddy is unreachable, or you want to debug a remote-vs-local
divergence, opt out:

```bash
bazel test --config=local-mac //...    # macOS host
bazel test --config=local-linux //...  # Linux host
```

These disable `--remote_executor` / `--bes_backend` and switch the
target platform to `@platforms//host`.

## Updating deps

Edit `pyproject.toml`, then regenerate the lockfile. Bazel picks up
the new deps on the next build.

```bash
uv lock
```

Reference the new package from a `BUILD` file with
`deps = ["@pypi//<package_name>"]`.

## Why this shape

- **`aspect_rules_py` + `uv`** — `rules_python`'s native pip resolution
  is slower and less expressive than letting `uv` resolve, then
  pointing Bazel at the resulting lockfile. The `@pypi` hub generated
  by the `uv.project()` extension exposes one repo per locked package.
- **`toolchains_buildbuddy`** — pre-baked Linux x86_64 platform and
  GCC toolchain that match BuildBuddy's worker image. Avoids
  hand-rolling an RBE platform.
- **`try-import .buildbuddy.auth.bazelrc`** — keeps the secret in a
  mode-600 file out of the committed `.bazelrc`. The file is in
  `.gitignore`; a missing file just disables remote-exec auth instead
  of failing the build.
- **`--remote_upload_local_results=false` by default** — personal CAS
  keys still couldn't write to the action cache, but this is the
  second layer of defense. CI flips it to `true` via
  `--config=remote-ci`.
