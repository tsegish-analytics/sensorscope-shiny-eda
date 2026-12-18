# SensorScope Phase 6 initial audit

Inspection was done before the Phase 6 documentation was written. `source_backup/` was not edited. Nothing was committed or pushed.

## 1. Repository

- One local commit on `main`: `16070db` “Add the SensorScope Phase 1 application skeleton.”
- No remote is configured.
- GitHub CLI `gh` is not on `PATH`, so authentication could not be checked.
- Phases 2–5 are present in the working tree and are not committed. That includes the analytical modules, tests, phase reports, `DESCRIPTION` 0.5.0, and `renv.lock`.
- Tracked paths from the Phase 1 commit include `source_backup/global.R`, `source_backup/server.R`, and `source_backup/ui.R`. `data/.gitkeep` is tracked. No CSV is tracked.

## 2. Documentation that is out of date

`README.md` is still a short status note. It tells a reader to copy the CSV from `source_backup/`, which is true only on a machine that already has that local copy. A clone will not contain the CSV, because `source_backup/*.csv` and `data/*.csv` are ignored. The README does not describe the features, the methods, the install steps, or how to stop the app.

There is no `docs/` directory. The phase reports under `reports/` are the working record. They are accurate for their phases and are not a portfolio introduction.

`dataset_profile.md` still says the application has no time-axis plot. That was true at the audit. Phase 4 added the Time tab. The profile should stay as the Phase 1 record. The new methodology note should describe the current app.

## 3. Dependencies

`DESCRIPTION` imports shiny, bslib, ggplot2, dplyr, GGally, visdat, DT, vcd, and patchwork, and suggests testthat and renv. R is `Depends: R (>= 4.5.0)`. `renv.lock` records R 4.5.3 and CRAN `https://cloud.r-project.org`.

The running app does not call `tabplot`, `ffbase`, `corrgram`, or `car`. Those names remain in `source_backup/` and in the historical reports. `.renvignore` excludes `source_backup/` from renv discovery. The dependency test checks that `tabplot` and `ffbase` are absent from `DESCRIPTION`, `app.R`, and `renv.lock`.

`bit` and `bit64` are still in the lockfile as transitive packages. The app does not call them. They were not removed in this audit.

The loader walks upward until it finds `app.R` and `DESCRIPTION`, then reads `data/Ass1Data.csv`. It does not depend on the original assignment working directory.

## 4. Files that should not be published

- `data/Ass1Data.csv` and `source_backup/Ass1Data.csv` are on disk and ignored. They must stay untracked.
- `Rplots.pdf` is a stray plot file and is already ignored.
- `renv/library/` is ignored. The committed `renv/` pieces are the activation scripts and the lockfile, which is the right split.
- No API key, password, token, or private connection string was found in the project source. Email addresses in `renv.lock` are public maintainer addresses from CRAN package metadata.

## 5. Personal information already in history

`source_backup/ui.R` is the only project file that contains the original assignment window title and the phrase used for a student identifier. The title is 70 characters. The same file is in commit `16070db`. A search of the other project files did not find that title. `tests/testthat/test-title.R` looks for the phrase so the running app cannot grow a copy of it. That test does not store the identifier.

The dataset file itself is not in history. `git ls-files` lists no CSV.

This is an unresolved publication issue. Pushing `main` as it exists would publish that first commit, including the original UI. Phase 6 does not rewrite history and does not edit `source_backup/`.

## 6. What Phase 6 will add

- A portfolio `README.md`.
- `docs/data_dictionary.md`, `docs/analytical_methodology.md`, `docs/technical_architecture.md`, and `docs/development_history.md`.
- Screenshots taken from the running app, stored in `docs/images/`.
- `reports/phase6_security_audit.md` and `reports/phase6_completion.md`.
- A proposed commit plan. No commit, no push, and no public repository.
