# Code review

## Checklist for every change
1. Correctness: values, flags and enums used exactly as intended; formulas
   match the documented math; control flow matches the documented cycle.
2. Config over hardcoding: tunables in config, invariants in constants,
   new keys validated.
3. Reuse: no second helper for an existing job; shared pipelines used, not
   duplicated.
4. Test quality: real code paths, realistic mocks, redundant tests removed.
5. Error handling: specific exceptions, no silent `None`, degrade vs crash
   chosen deliberately.
6. Minimal and forward-looking: no speculative fallbacks, backups or
   compat shims; removed means gone.
7. Concurrency: no mutation across `await` without a swap or lock; task
   criticality respected.
8. Logging: every decision reconstructable; tags and levels right.
9. Performance: measure before optimizing and show the numbers; no I/O,
   INFO logging or model calls inside hot loops. Deterministic work is code;
   a model call belongs only in an analysis tier, never in an execution
   path.

Findings cite the rule they violate with `file:line`. "Looks weird" is not
a finding. A finding that is a bug gets fixed. The project's `TODO.md`
holds only what cannot be done yet, and it is worked through proactively.

## Change gating scales with risk
- Cosmetic (logs, comments, docs) with passing tests: just do it.
- Refactor with no behavior change: do it, say so.
- New dependency or build change: call it out for review.
- Anything that moves money, touches persisted state or external
  integrations: the user reviews, however small the diff. Strategy or
  risk-parameter changes come with backtest evidence (hypothesis, variant,
  real vs counterfactual over the same range, expected lift and downside).
- Reversibility before autonomy: only changes `git revert` undoes without
  data loss may go in without review.

## Fresh-eyes review
Use the `code-reviewer` subagent (read-only, no carryover context) after a
major feature, monthly when nothing big shipped, and whenever a rules file
gains a rule, to catch existing code that now violates it. It only
surfaces. The session that ran it then fixes the bugs it found without
waiting to be asked, and brings the user only the findings that are a
choice of design.
