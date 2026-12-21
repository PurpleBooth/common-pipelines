# ADR-0001: Self-test composite actions with callable test workflows

## Decision

Each composite action under `.github/actions/` gets a job in
`.github/workflows/test-action.yml` that invokes it via
`uses: ./.github/actions/...` and asserts on its outputs and on the
effect of running the installed tool.

## Why

Composite actions are shell steps, so they cannot be unit-tested in
isolation; the `workflow_call` workflow is the smallest faithful harness
that runs the real `GITHUB_OUTPUT` / `GITHUB_PATH` / cache mechanics.
Consumers depend on this repo through exactly that surface, so the
workflow doubles as the contract test.

## Consequences

- New actions must add a matrix case to `test-action.yml` (see
  `docs/MAP.md`).
- Tests run on ubuntu only; widen the matrix when an action needs
  another platform.
- The cache-hit path is exercised implicitly by repeated runs of
  pinned-version cases, not by an artificial in-run double install.
