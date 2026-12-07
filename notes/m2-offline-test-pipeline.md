# M2 offline TEST pipeline

The macOS trial verified an end-to-end pipeline with synthetic survey inputs. This checkpoint is for development. It does not establish production readiness or Windows compatibility.

## Package checkpoints

| Package | Commit | Change |
|---|---|---|
| Stamp | [`a941313`](https://github.com/randrescastaneda/stamp/commit/a9413131b4ef0302ff3ab7b4803f98ed9249af35) | Verify exact inputs and read saved versions from an isolated copy. |
| `pipster` | [`1a35556`](https://github.com/PIP-Technical-Team/pipster/commit/1a3555647f7389f0e7e19ac24abba959181970e0) | Calculate a weighted survey mean. |
| `pipload` | [`83a187a`](https://github.com/PIP-Technical-Team/pipload/commit/83a187acb402477faa97f574aef5907bf6262f67) | Open a named TEST release at its exact saved versions. |
| `pipdata` | [`6454956`](https://github.com/PIP-Technical-Team/pipdata/commit/6454956197959892a7cd1a7f824ed5939d6901e8), [`be161e5`](https://github.com/PIP-Technical-Team/pipdata/commit/be161e51230ad4e5baee453da46c2a17273a3cba) | Connect the calculation, save the release, and check selective reruns. |

## Verified on macOS

- The pipeline built and reopened two named TEST releases. It read the exact saved version even when a newer version was available. It stopped when the requested version was missing. Reopening ran no Stamp recipes.
- An unchanged request and an edit to an unused CPI value ran no survey work. The approved used-CPI fixture refreshed the affected survey's price inputs once, adjusted welfare once, and calculated the mean once. It did not rerun cleaning or change the original release.
- In the two-survey test, the changed survey's weighted mean went from 6 to 9. The other survey's mean stayed at 24 and none of its four stages ran.
- The full Stamp suite passed 4,292 checks. Selected tests passed in `pipload` (1,024 checks) and `pipdata` (832 checks). The final two-survey test passed 135 checks; four related `pipdata` tests passed 259 checks. The selected test counts are from separate runs and overlap.

Windows testing is deferred. The full `pipdata` and `pipload` suites were not run. No real survey data or production storage was used in this trial.
