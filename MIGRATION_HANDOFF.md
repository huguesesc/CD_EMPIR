# Migration handoff — Maternal labour-force participation

Prepared 2026-11-17 for private GitHub migration to another machine.

## Current state

The substantive working root is CD_EMPIR/ (contains .here). Saved revisions find pre-existing convergence and reject parallel trends. Treat causal claims cautiously. R scripts and results are preserved; no analysis was rerun during migration.

## Read first

CD_EMPIR/paper.tex; fable5_audit/07_implementation_results.md; fable5_audit/08_data_shopping_list.md

## Restart

Restore the omitted IPUMS files to CD_EMPIR/data_empir/ using authorized access, then inspect the revision scripts before rerunning. The expanded extract was previously reported to lack SEX; check the actual schema before use.

Clone this repository, inspect local AGENTS.md files, recreate the documented environment, and use repository-relative working directories. Historical documents may contain old Windows paths; they are preserved as provenance. Some browser/QGIS artifacts may need path repair on the destination.

## Preservation and validation

Source files were copied without edits and SHA-256 checked. MIGRATION_MANIFEST.csv records the copied/extracted bytes. Migration checks establish file integrity, not scientific validity or runtime reproducibility. No research pipeline or historic test suite was rerun. Existing source folders remain untouched. Caches, installed environments, Git metadata and local agent settings are excluded. This is a new snapshot history.

## Data and rights

Private research backup only. Original source licences, citation and access restrictions still apply; no new blanket licence is granted. Consult existing source registers. IPUMS microdata are excluded from CD_EMPIR; see DATA_RESTORE.md there.
