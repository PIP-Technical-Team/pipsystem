# Offline TEST release: macOS pipeline handoff

## Run 20261207T185733Z

- The user deferred Windows testing for now and identified a working pipeline as the immediate goal. This is a deferral, not a Windows pass or a change to the plan's cross-platform requirement.
- The [exact plan](../plans/2026-12-03-m2-build-and-reopen-an-offline-test-release.md) passed `cg-render-artifact --validate-only` before the handoff update. Hub checkout: `main` at `db9f04a9d80d1064ebda227ddba64b174bcc75a6`. No package source was edited and no tests were rerun for this scope decision.
- The [installed macOS evidence](2026-12-07-m2-build-and-reopen-an-offline-test-release.md#host-status-and-handoff) verifies the offline synthetic pipeline through V1-V6. It builds, saves and reopens named releases at their exact saved versions, with no observed recalculation on reopen. The [two-survey run](2026-12-07-m2-build-and-reopen-an-offline-test-release.md#two-survey-replay) measured the changed survey's mean going from 6 to 9. The unchanged survey kept its mean of 24 and ran none of the four stages. The approved used-CPI exception and its original failure remain in the earlier evidence.

## Disposition

| Scope | Status |
|---|---|
| End-to-end offline synthetic pipeline on macOS | PASS for the immediate trial, based on existing V1-V6 evidence |
| Windows | NOT RUN; deferred by the user for this trial |
| Full `pipdata` and `pipload` suites | NOT RUN in full; prior selected checks passed |
| Whole-plan platform and review gate (V7) | NOT RUN as a complete gate; no phase or plan completion claimed |

## Gaps And Next Action

Use the verified macOS pipeline as the basis for further development. No Windows setup, CPI decision or additional run is needed for this handoff. When cross-platform verification is needed, resume the existing plan on matching source revisions and local changes and record Windows execution and remaining full-package checks. No live inputs, production readiness, publication, commits or external tracking updates are part of this handoff. The canonical plan body and previous reports remain unchanged.
