# Final pre-commit security check

Date of verification: 19 December 2026.

Outcome: **PASS — ready for user commit approval.**

No commit was created. No remote was configured. Nothing was pushed.

## Staged files

97 files are staged on `main`. The index has no commits. `git status --short` shows only those staged additions. `git ls-files --others --exclude-standard` is empty, apart from this report, which was written after the scan and is not staged.

## Exact-identity search

The personal name, the student identifier, and the original window title were read from local `source_backup/ui.R` and used only as search values. They are not reproduced here.

The search covered every staged file, including images as raw bytes. It looked for:

- The full name.
- The name in lower case and upper case.
- The name with changed spacing, hyphens, and commas.
- First-and-last and last-then-first forms.
- Each name part of four or more characters.
- The identifier as stored.
- The identifier with a space, a hyphen, or grouped digits.
- The course code taken from the original title.

Result: no matches in the 97 staged files.

`tests/testthat/test-title.R` contains the label it searches for so the running application cannot grow a copy of the original title. It does not contain the identifier.

## Personal-information scan

- No email address appears in a staged file other than `renv.lock`.
- `renv.lock` contains 309 addresses from public CRAN package metadata. They are maintainer contacts, not a project mailbox.
- No Windows user directory and no home-directory path appears in the staged files.
- The course code from the original title does not appear in the staged files.
- The configured Git author name and email do not contain the original name or the identifier. Those configured values were not printed. A future commit will record whatever Git author is configured at that time.

## Secret scan

No staged file contains an assigned API key, password, token, or private key. Mentions of those words are the Shiny source filename listed in `renv.lock`, the environment-variable names `renv/activate.R` reads, and the earlier audit sentences that record that no credential was found.

## Screenshot inspection

The five staged screenshots were opened and checked. Image bytes and image metadata were also scanned for the original name, identifier, and course code.

| File | What is visible |
| --- | --- |
| `docs/images/overview.png` | Filter sidebar and summary counts. No personal name and no row-level records. |
| `docs/images/correlation.png` | Pearson heatmap for the sensor columns. |
| `docs/images/missingness.png` | Missing percent by sensor. |
| `docs/images/groups.png` | Prefix counts and summary statistics, plus boxplots and violins. No individual row identifiers. |
| `docs/images/time.png` | Four sensor series against the date axis. No individual row identifiers. |

`docs/images/outliers.png` is not staged. The phase-report chart files that are staged were included in the byte scan and did not contain the original identity.

## Git exclusion verification

| Check | Result |
| --- | --- |
| CSV tracked | 0 |
| `source_backup/` tracked | 0 |
| Outlier screenshot tracked | 0 |
| Unexpected untracked, non-ignored file before this report | none |
| Remote | none |
| Commit `16070db4199f0f9890549fddd99b29c51b7f4d01` in the new repository | absent |
| Backup at `C:\Users\tsegish\Projects\SensorScope-history-backup-16070db\.git` | still that same commit |

## Local dataset preservation

These files still exist on disk and are ignored:

- `data/Ass1Data.csv`
- `source_backup/Ass1Data.csv`
- `docs/images/outliers.png`

`source_backup/ui.R` is also still present and ignored. Nothing in `source_backup/` was edited. Nothing was deleted.

## Test results

The complete suite was run after the scan:

`[ FAIL 0 | WARN 0 | SKIP 0 | PASS 252 ]`

No test or application file was changed to obtain that result.

## Outstanding notes

- This report is untracked. The approved 97-file index does not include it yet.
- The first commit will store the Git author already configured on this machine. That author does not match the original interface identity. Confirm it is the author you want before committing.
- The five screenshots and the phase-report charts show aggregate measurements from the local dataset. They do not show the original personal identity.

## Recommended commit

When you approve the commit, the suggested message is:

```text
Build SensorScope sensor exploration platform
```
