# Engineering

Distilled from the user's projects. Project-agnostic; a project's own
`CLAUDE.md` names the concrete files (config, constants, helpers) these rules
refer to. Read it before working there.

## Workflow
- `README.md` is a project's single entrance; `CLAUDE.md` its conventions;
  `TODO.md` its single backlog. A bug that is found is fixed, not parked
  there. What cannot be done in the same change goes into `TODO.md` with
  `file:line`, why it is deferred, and the concrete next step, and the
  backlog is then worked through without waiting to be asked. Delete the
  entry in the commit that resolves it.
- Run the full test suite before every commit. Never skip or weaken a test
  to get green.
- Commit and push together, always. Subject: `area: what changed`, lowercase,
  imperative. Body: why, with the evidence and numbers that justified it.
  Never leave commits local.
- Keep branches and worktrees few: local disk is tight. Merge finished work
  into `main` as soon as it is verified, then delete the branch and its
  worktree. Afterwards clear the build caches that work left (Xcode
  DerivedData, `.build`, scratch files); they regenerate on the next build.
- Fix once, fix everywhere: when fixing a bug, search the codebase for the
  same pattern and extract the fix into a shared helper.

## Code style
- English for all comments, docstrings, identifiers and log messages.
- One standard logger per module, named after the module. No custom names.
- Async code is async all the way; the event loop starts only at entry
  points.
- No magic numbers: tunables in the project's config with bounds-checked
  validation at every entry point, invariants in a constants module, safety
  rules deliberately hardcoded so they cannot be bypassed. A new config key
  ships with validation and a test of its default.
- DRY: look for an existing helper before writing one. Shared execution
  paths (submit, persist, notify) go through one pipeline so every caller
  gets identical behavior and audit trail. Decide where the data lives;
  execute through the shared path.
- One way to do a thing. Extend configs with overlays; never copy-paste.

## Minimal and forward-looking
- No speculative fallbacks, backup copies, or backward-compat shims. Add a
  fallback only for a real, current operating condition, and log it at
  WARNING so the degradation is visible.
- Fail loud: raise, or log ERROR and stop. A quiet default is a wrong
  answer nobody sees.
- Removed means gone: no commented-out code, no "X was removed". Git
  history is the record.
- Migrate all callers and delete the old path in the same change.

## Error handling
- Catch specific exceptions at external call sites. Programming errors
  (`TypeError`, `AttributeError`, `KeyError`, `ValueError`) propagate.
- Every `except Exception` justifies itself in a comment.
- Never return `None` on failure without an ERROR log with enough context
  to diagnose it later.
- Degrade on external failures (skip, retry next cycle); crash on bugs and
  let the top-level handler log the stack trace.
- State files are written atomically (temp file + rename). Session and
  connection setup is guarded by a lock; on auth failure, clear the session
  so the next call re-authenticates.

## Concurrency
- Any mutation across an `await` boundary is a potential race. Prefer
  atomic reference swaps over incremental mutation of shared structures.
- Tasks of different criticality are never gathered together. A critical
  task dying shuts the service down; a non-critical one is logged and
  restarted.
- Dedup gates for side effects (one reservation before one submission).

## Logging
- Structured, bracketed tags per concern (`[IO:*]`, `[ORDER:*]`,
  `[GUARD:*]`, `[RISK:*]`, ...). Log every decision with enough context to
  reconstruct it: ids, inputs, reason, source.
- External calls: result at INFO, failure at ERROR with the exception.
  Per-item work inside loops at DEBUG.
- Console output at WARNING when stdout is redirected; INFO lives in the
  rotating log file.
- "Did X happen, how often?" is answered from a structured event or audit
  log by exact event type, never by grepping freeform logs.

## Tests
- Every public method has a test, with corner cases: zero, negative,
  empty, boundary.
- Tests exercise the real code path. A mock that fills instantly or
  returns unrealistic values hides the bug the test exists to catch.
- Floating point compares with a tolerance, never `==`.
- The suite never depends on the wall clock, the environment, or network.
  Pin time explicitly; prove it both ways.
- Prefer updating an existing test to adding one; delete tests a refactor
  made redundant. Quality over quantity.
- Opt-in integration tests skip via env var for speed, never for safety.
  Safety against hitting production is structural and tested.

## Comments
- Explain why, never what or how. Delete comments that restate the code.
- Forward-looking: no dates, no "this fixes", no one-off identifiers from
  a conversation. If the comment only commemorates a bug, the regression
  test is the artifact; delete the comment.
- Numbered steps only when they reference a durable, documented process
  that the same numbers refer to elsewhere.
- No decorative dividers. Docstrings for classes and methods.
- Keep: design rationale, race explanations, precision gotchas, surprising
  third-party API behavior, why-X-over-Y trade-offs.

## Docs
- Forward-looking like comments: how things work now, never how they came
  to be. No version snapshots; reference the canonical source.
- Facts stated in two files must agree. Before changing a fact, grep every
  `.md` and update each occurrence in the same change.
- A change to a public interface, config schema, schedule, subsystem, or
  removed feature triggers a doc audit. Obsolete files are `git rm`'d.
