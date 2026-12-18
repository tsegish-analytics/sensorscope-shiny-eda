# SensorScope Phase 6 security audit

This review is the gate before any GitHub publication. Nothing was pushed. No remote was created. Git history was not rewritten. `source_backup/` was not edited. The dataset file was not edited.

**Publication is not safe to proceed** until the history issue in section D is resolved by an explicit decision.

## A. Dataset protection

Checked:

- `.gitignore` excludes `data/*.csv` and `source_backup/*.csv`.
- `git status` shows no CSV as staged or unstaged.
- `git ls-files "*.csv"` is empty.
- `git log --all --full-history -- "*Ass1Data*"` is empty.
- The only commit, `16070db`, does not list a CSV. Its tracked `data/` entry is `data/.gitkeep`.
- `source_backup/Ass1Data.csv` and `data/Ass1Data.csv` are present on this machine and ignored.

The original dataset is not in the Git history that exists today. Ignoring the file now matches that history: it was never committed.

`docs/images/` contains six screenshots of the running application. They show summary counts and, on the outlier tab, ten identifier values with the matching sensor readings. They do not contain the CSV. They are a sample of the local file. Drop `docs/images/` before a commit if those sample values should stay off the remote.

## B. Personal information

Searched the project tree, excluding the installed `renv` library, for the student identifier, the personal name in the original window title, the course code in that title, home-directory paths, and the phrase the title test rejects.

| Check | Result |
| --- | --- |
| Personal name, student identifier, and the original window title | Only `source_backup/ui.R` |
| Home-directory paths in `R/`, `modules/`, `app.R`, `docs/`, `reports/`, and `README.md` | None |
| `tests/testthat/test-title.R` | Searches for the phrase. It does not store the identifier |
| `DESCRIPTION` authors | `person("SensorScope", "maintainers", ...)` |
| Screenshots | Window title is SensorScope. No personal name and no student identifier |

`source_backup/ui.R` is tracked. It is in commit `16070db`. The running application does not use that title. Phase 6 does not remove the file and does not edit `source_backup/`.

Email addresses in `renv.lock` are public CRAN maintainer addresses stored in package metadata. They are not project credentials.

## C. Secrets

Searched project source, markdown, and the lockfile for API keys, passwords, tokens, private keys, and connection strings. No project secret was found. Nothing secret is reproduced here.

`.gitignore` now also excludes `.env`, `*.env`, `credentials.json`, and `desktop.ini`. No such file is present.

## D. Git history

- Branch: `main`.
- Remote: none.
- Commits: one, `16070db`, “Add the SensorScope Phase 1 application skeleton.”
- That commit tracks `source_backup/global.R`, `source_backup/server.R`, and `source_backup/ui.R`.
- Phases 2–6 are uncommitted.

Pushing `main` as it exists would publish the original interface, including the personal name and the student identifier, to anyone who can read the repository. A private repository still shares that commit with every collaborator.

History was not rewritten. Two choices remain, and either one needs an explicit decision:

1. Accept that a strictly private repository will contain the original interface in its first commit, and limit who can see the repository.
2. Approve a history rewrite, or a new repository created from a tree that omits `source_backup/ui.R`. That work has not been done.

Until one of those is chosen, do not create the remote and do not push.

## Actions taken

- Confirmed the CSV is untracked and absent from history.
- Confirmed the identifier is confined to `source_backup/ui.R` in the working tree and in the first commit.
- Removed a temporary privacy-scan script and a stray `Rplots.pdf` earlier in this phase. Neither was tracked.
- Extended `.gitignore` for local secret filenames and `desktop.ini`.
- Left `source_backup/` unchanged.
- Did not rewrite history, commit, or push.

## Outstanding issues

1. **Critical.** `16070db` tracks `source_backup/ui.R`, which contains a personal name and a student identifier. Publication waits on a decision.
2. **Review.** Screenshots in `docs/images/` show a sample of dataset values. They are suitable for a private portfolio if that sample is acceptable.
3. GitHub CLI `gh` is not on `PATH`, so authentication could not be checked. No token was requested.

## Publication decision

Do not publish yet. The dataset file itself is protected. The first commit is not safe to push until the history decision above is explicit.
