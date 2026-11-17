# 05 — Prompt for the Next Implementation Round

Copy-paste this to the next agent (or a future session). It assumes the audit in `fable5_audit/` has been read and accepted.

---

You are implementing the Tier-1 revisions from `fable5_audit/03_high_value_revision_plan.md` for the she-cession paper in `CD_EMPIR/CD_EMPIR/`. The audit findings are already verified — do not re-audit; implement and re-verify numbers.

**Environment**: R with data.table, fixest, ggplot2, modelsummary, here. If R is not installed, install it first (or run the equivalent in Python with pyfixest, but R keeps consistency with existing scripts). Data: `data_empir/cps_00012.csv.gz` (9.06M rows). Never overwrite the original scripts; create `empirical_project/revision_2026_07/` for new code and outputs.

**Tasks, in order:**

1. **Control-group fix.** New script `01_control_groups.R`: build `true_childless = NCHILD==0` and `older_child_only = NCHLT5==0 & NCHILD>0`. Run the phase DiD (identical spec to `analysis.R` model m2: LPM, `AGE + i(educ_f) | statefip_f + date`, WTFINL weights, state clusters) on three samples: baseline, treated-vs-true-childless, treated-vs-older-child-only. Export one table. Expected (from raw-mean pre-check): recovery coefficient stays positive vs true childless.

2. **Pre-trend joint test.** Re-run the event study from `analysis.R` §7, then joint Wald test of all lead interactions (τ = −27…−2, excluding ref −1). Report F and p. Add the p-value to the fig2 note. Also produce a fake-cutoff distribution: re-estimate the simple DiD assigning fake onset to each month Jul 2018–Jun 2019 (sample: 2018–2019 only), collect the fake "post" coefficients, and plot them against the real recovery estimate.

3. **Telework, both margins.** Extend `mechanism_wfh.R` Test 2: extensive margin `tele_any = TELWRKHR>0 & TELWRKHR<997` on employed women with `date >= 202210` (the question does not exist before October 2022 — do NOT use Jan–Sep 2022). Regressions: `tele_any ~ has_young_child + AGE + i(educ_f) | statefip_f + date` and with `*college` interaction. Keep the existing intensive-margin hours regression. Export both. Expected raw shares: mothers ≈25.4%, others ≈22.0%.

4. **Re-run `mechanism_wfh.R` step 1** and record the college-share validation numbers (expected ≈47.5% vs ≈29.8%).

5. **New robustness table** replacing Table 4: (a) age 25–50; (b) true-childless control (from task 1); (c) employment outcome `emp = WKSTAT %in% 11:42`; (d) treatment child<6 via `YNGCH <= 5`; (e) drop year 2020. Same spec throughout.

6. **Paper edits** in `paper.tex` (make a backup copy first): apply every row of the overclaim table and the paste-ready blocks in `fable5_audit/04_rewrite_suggestions.md`, filling ⟨placeholders⟩ with the numbers from tasks 1–5. Global rename: "childless women" → "women without young children" (title of Tables/Figures included; keep prose grammatical — do not blind sed). Fix the placebo description (extract starts 2018; the current "2016–2019 / four-year series" text is false). Rename "Single" column to "Non-married". Replace 50.9%/33.3% with task-4 values.

7. **Recompile** the PDF (pdflatex ×2) and confirm: no "childless" remains except where explicitly discussing the mislabel; all table numbers match the new generated outputs; the joint pre-trend p-value appears in the event-study note.

**Report back**: a table of old vs new headline coefficients (baseline recovery, true-childless recovery, married, college, telework extensive margin), the joint pre-trend F/p, and any result that materially changed the paper's claims. If the true-childless recovery coefficient loses significance or flips sign, STOP and flag it before editing the paper's framing — that outcome changes the thesis, not just the wording.
