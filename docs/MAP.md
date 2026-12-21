# System map

## Component map

    github-common-pipelines — reusable GitHub Actions workflow library
    ├── .github/workflows/          14 callable workflows (workflow_call contract for consumer repos)
    │   ├── Check family: rust-check · shell-check · markdown-check · specdown-check
    │   │                · commit-check · actionlint-check · test-action
    │   ├── Docker family: docker-build · docker-push · bake-build · bake-push
    │   └── Release family: release (push-only, this repo's releaser) · release-rust-binary
    │                      · release-rust-library · release-rust-bake-assets
    ├── .github/actions/            composite actions: install-cocogitto (Linux x86_64 only)
    ├── Local dev: Makefile · test.sh · cliff.toml · cog.toml
    └── Dogfood target: Cargo.toml (sdfyrnntrwb) · Dockerfile · src/main.rs

Every workflow exposes a `workflow_call` entry point for consumer repos;
`release.yml` is push-only on main. The repo dogfoods its own check
family (rust-check, shell-check, markdown-check, specdown-check,
commit-check, actionlint-check, test-action, docker-build) on every push
and PR.

## Data stores

None. Outputs land in: GitHub Actions cache (`actions/cache`), GHCR
images (`docker-push`, `bake-push`), GitHub Releases (`release*`).

## One data flow

The repo's own release spine (main push):

``` mermaid
sequenceDiagram
    participant push as Push to main
    participant lint as lint-pipeline (external, actionlint)
    participant rel as release.yml · release job
    participant gh as github-release job
    push->>lint: run actionlint over workflows + actions
    lint->>rel: pass
    rel->>rel: cog bump --auto (commit + tag, pushes tag)
    rel->>gh: current_version / previous_version
    gh->>gh: git-cliff changelog → ncipollo release
```

The spine a consumer sees is the same jobs, one level removed: their
caller workflow invokes `release-rust-binary` / `release-rust-library` /
`docker-push` via `workflow_call` with `current_version` /
`previous_version`.

## Rationale & expected changes

Structural choices live in `docs/adr/`:

- [ADR-0001](adr/0001-self-test-composite-actions.md) — the library
  self-tests its composite actions with callable test workflows.

Expected next: more composite actions (each gets a case in
`test-action.yml`), checkout pin normalization continues as renovate
bumps land.
