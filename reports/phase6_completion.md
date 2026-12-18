# SensorScope Phase 6 completion

Documentation, repository preparation, and the security checks are done. Nothing was committed, pushed, or published. Phase 7 has not started. `source_backup/` was not edited. The dataset file was not edited.

## 1. Executive summary

SensorScope now has a portfolio README, a data dictionary, a methodology note, an architecture note, a development history, and six screenshots taken from the running application.

The test suite was run after the README was written:

`[ FAIL 0 | WARN 0 | SKIP 0 | PASS 252 ]`

The dataset file is not tracked and is not in Git history. Publication is still blocked. The only commit, `16070db`, tracks `source_backup/ui.R`, which contains a personal name and a student identifier. History was not rewritten. GitHub CLI is not available in this environment, and no remote exists.

## 2. Documentation created

| File | Status |
| --- | --- |
| `reports/phase6_initial_audit.md` | Written before the documentation changes |
| `README.md` | Replaced the short Phase 5 note |
| `docs/data_dictionary.md` | New |
| `docs/analytical_methodology.md` | New |
| `docs/technical_architecture.md` | New, including a Mermaid diagram |
| `docs/development_history.md` | New |
| `reports/phase6_security_audit.md` | New |
| `reports/phase6_completion.md` | This file |

## 3. README improvements

The README now has the twelve requested sections: introduction, features, technology stack, screenshots, Windows-friendly installation, how to run and stop, the real directory layout, testing, methodology, data limitations, development history, and future work that is not yet built.

The install instructions tell a reader to place an authorised CSV at `data/Ass1Data.csv`. They no longer treat a copy from `source_backup/` as the path a fresh clone can use. The locked versions match `renv.lock` (R 4.5.3, Shiny 1.13.0, bslib 0.10.0, ggplot2 4.0.3, and the other direct packages).

The README does not contain the original window title or the phrase the title test rejects. The suite, which scans `README.md`, passed after the rewrite.

## 4. Screenshots created

Captured from the application on this machine, then stored in `docs/images/`:

| File | View |
| --- | --- |
| `docs/images/overview.png` | Overview cards and the shared filter sidebar |
| `docs/images/correlation.png` | Pearson heatmap |
| `docs/images/missingness.png` | Missing percent by sensor |
| `docs/images/outliers.png` | Fence table and the first flagged rows |
| `docs/images/groups.png` | D and G summaries and plots |
| `docs/images/time.png` | Four sensors against `Date` |

The preview server was stopped after the captures. The images show the local dataset. The outlier image includes ten identifier values and their readings.

## 5. Dependency and reproducibility review

Verified, not changed:

- `DESCRIPTION` 0.5.0 declares the packages the application calls: shiny, bslib, ggplot2, dplyr, GGally, visdat, DT, vcd, patchwork, with testthat and renv suggested. R is `Depends: R (>= 4.5.0)`.
- `renv.lock` records R 4.5.3 and CRAN `https://cloud.r-project.org`. The direct package versions in the README were read from that lockfile.
- `.renvignore` excludes `source_backup/`, so the frozen original does not pull archived packages back into the lockfile.
- `tabplot` and `ffbase` are absent from `DESCRIPTION`, `app.R`, and `renv.lock`.
- `bit` and `bit64` remain in the lockfile as transitive packages. The application does not call them. They were left in place.
- The loader finds the project by walking up to `app.R` and `DESCRIPTION`, then reads `data/Ass1Data.csv`. It does not depend on the original assignment working directory.
- Package versions were not updated.

Limitation: a clean restore into an empty library on another machine was not run. Consistency was checked earlier in this phase with `renv::status()`, which reported no issues against the project library already on this machine. The Phase 6 test run used that same library.

## 6. Security audit results

Full notes: `reports/phase6_security_audit.md`.

No API key, password, token, or private connection string was found. No secret is copied into this report.

**Publication is not safe to proceed.**

## 7. Dataset protection results

`data/Ass1Data.csv` and `source_backup/Ass1Data.csv` are on disk and ignored. `git ls-files` lists no CSV. The history of `*Ass1Data*` is empty. The first commit tracks `data/.gitkeep` only.

Screenshots are a separate, smaller exposure: they show a sample of values from that file. They are untracked until a commit includes `docs/images/`.

## 8. Personal information review

The personal name and the student identifier appear in `source_backup/ui.R` and nowhere else in the project tree. That file is already in commit `16070db`. `tests/testthat/test-title.R` searches for the phrase and does not store the identifier. The running title is SensorScope. The screenshots use that title.

Emails in `renv.lock` are public CRAN maintainer addresses. `DESCRIPTION` attributes the package to “SensorScope maintainers”.

## 9. Git history review

- Branch `main`, tracking no remote.
- One commit: `16070db` “Add the SensorScope Phase 1 application skeleton.”
- That commit includes `source_backup/ui.R`.
- Phases 2–6 are uncommitted.
- History was not rewritten.

## 10. Repository status

Working tree on `main`, no remote. Modified tracked files include `app.R`, `DESCRIPTION`, `README.md`, `renv.lock`, `.gitignore`, `R/roles.R`, and the Phase 1 modules. New files include the later `R/` and `modules/` code, the tests, `docs/`, `.renvignore`, and the phase reports from Phase 2 onward.

`.gitignore` now also excludes `.env`, `*.env`, `credentials.json`, and `desktop.ini`, in addition to the CSV, R session files, `renv/library/`, `Rplots.pdf`, and OS junk.

No commit was made.

## 11. GitHub remote status

No remote is configured. `gh` is not on `PATH`, so authentication could not be checked. No token was requested.

Intended name, when a remote is eventually created: `sensorscope-shiny-eda`. It must be private. It was not created.

## 12. Outstanding issues

| Item | State |
| --- | --- |
| Documentation, screenshots, tests, security write-up | Completed |
| Test result `[ FAIL 0 | WARN 0 | SKIP 0 | PASS 252 ]` | Verified this phase, after the README was written |
| `renv::status()` consistent with the local project library | Verified earlier this phase |
| Clean-machine `renv::restore()` | Not run |
| Commit and push | Awaiting approval |
| History decision for `source_backup/ui.R` | Awaiting a decision. This blocks publication |
| `gh auth login` | Blocked here. The login has to be completed by the user |
| Phase 7 deployment | Not started |

## 13. Recommended next steps

1. Decide what to do with the first commit:
   - Accept that a strictly private repository will contain the original interface, and limit who can see it, or
   - Approve a fresh history that omits `source_backup/ui.R`.
2. Decide whether `docs/images/` should be committed. The outlier screenshot shows ten rows from the local file.
3. After both decisions, approve the commit plan below.
4. Install GitHub CLI, run `gh auth login`, and only then create a **private** repository named `sensorscope-shiny-eda`.

Do not push before those decisions.

### Proposed commit plan

Not executed. Later phases edited files that Phase 2 also touched, so splitting `app.R` and the shared modules into one commit per phase would need hunk-level staging. The practical grouping is:

1. **Application through Phase 5.** `app.R`, `DESCRIPTION`, `renv.lock`, `.renvignore`, `R/`, `modules/`, and `tests/testthat/`.
2. **Phase notes.** `reports/phase2_completion.md`, `reports/phase2_examples/`, and the matching Phase 3, 4, and 5 reports and examples.
3. **Portfolio documentation.** `README.md`, `docs/`, `reports/phase6_initial_audit.md`, `reports/phase6_security_audit.md`, and this file.
4. **Repository hygiene.** `.gitignore`.

Leave `data/*.csv` and `source_backup/*.csv` untracked. Do not add a further change to `source_backup/`.

### Commands to run only after approval

These are not to be run as part of Phase 6.

```powershell
gh auth login
gh repo create sensorscope-shiny-eda --private --source=. --remote=origin --description "Explore Sensor Data. Discover Patterns."
```

`git push -u origin HEAD` comes after the commits exist and after the history decision is explicit. Do not pass `--public`.
