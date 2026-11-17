# 03 — High-Value Revision Plan (ranked)

Effort estimates assume R + fixest available and the existing scripts as the base. Everything in Tier 1 is achievable in ~2 focused days.

## Tier 1 — must do (credibility-critical)

### T1.1 Rename the control group everywhere + true-childless robustness
- **Benefit**: removes the paper's single biggest attack surface; costs nothing substantively (raw check says the result survives).
- **Files**: `paper.tex` (abstract, §1, §3.3, §4.1, Tables 1–4 labels/notes, Fig 1–2 legends via `analysis.R` §6, conclusion); new code in `analysis.R`.
- **Implementation**:
  ```r
  dt[, true_childless := as.integer(NCHILD == 0)]
  dt[, older_child_only := as.integer(NCHLT5 == 0 & NCHILD > 0)]
  # (a) treated vs true childless
  mA <- feols(lfp ~ has_young_child*(acute+reopen+recovery) + AGE + i(educ_f) | statefip_f + date,
              data = dt[has_young_child==1 | true_childless==1], weights=~WTFINL, cluster=~statefip_f)
  # (b) treated vs older-child-only
  mB <- feols(..., data = dt[has_young_child==1 | older_child_only==1], ...)
  ```
- Report both next to the baseline in a new robustness table. Label baseline control "women without a child under five" throughout. In the text, note the acute/recovery attenuation logic (older-child mothers were partially treated → baseline is conservative).

### T1.2 Fix the placebo: correct text, replace test
- **Benefit**: removes a factual error and the weakest section; upgrades pre-trend evidence to referee standard.
- **Files**: `paper.tex` §6.3 + both endogeneity table notes; `analysis.R` / `endogeneity_checks.R` §12.
- **Implementation**: (i) correct "2016–2019" → the truth, or drop the current placebo entirely; (ii) add joint pre-trend test:
  ```r
  wald(es, keep = "rel_time::-(2[0-7]|1[0-9]|[2-9]):")   # leads τ=-27..-2, adjust regex
  ```
  report the F-stat and p in the event-study figure note; (iii) optional: loop fake cutoffs over every month Jul 2018–Jun 2019, plot the distribution of fake "recovery" coefficients vs the real +0.016.

### T1.3 Report the telework evidence honestly (both margins)
- **Benefit**: converts a suppressed-result liability into the paper's most direct mechanism evidence.
- **Files**: `mechanism_wfh.R` (extend Test 2), `paper.tex` §7.
- **Implementation**:
  ```r
  dt[, tele_any := as.integer(TELWRKHR > 0 & TELWRKHR < 997)]
  emp <- dt[lfp==1 & date >= 202210]           # employed, question universe Oct 2022+
  m_ext <- feols(tele_any ~ has_young_child + AGE + i(educ_f) | statefip_f + date,
                 data = emp, weights=~WTFINL, cluster=~statefip_f)
  # plus college interaction: tele_any ~ has_young_child*college + ...
  ```
  Verified raw numbers to expect: mothers 25.4% vs others 22.0% teleworking; +3.1pp gap within college, +1.1pp within non-college; intensive margin −0.38 hrs (report it too). Frame all as descriptive, post-Oct-2022, employed-only.

### T1.4 Reconcile the WFH validation statistic
- Re-run `mechanism_wfh.R` step 1; replace 50.9%/33.3% in `paper.tex` (§7.3, Table 5 note, Table 6 note) with the reproduced 47.5%/29.8% (or whatever the rerun gives). Minutes.

### T1.5 Overclaim language pass
- Apply the table in `04_rewrite_suggestions.md`. Hours. Includes: "first systematic measurement", "confirms Goldin", "ruled out", "cannot be explained by", "tracks WFH feasibility directly", "entirely concentrated", "same age bracket", "childless".

## Tier 2 — should do (referee-proofing)

### T2.1 Age-restricted robustness (25–50)
One line of data filtering; addresses the 9-year age gap + linear-age under-control. Expect the treated/control LFP levels to converge; the recovery coefficient is informative either way.

### T2.2 Employment as secondary outcome
`emp := WKSTAT %in% 11:42` (already computed for the telework sample). Re-run phase DiD. Distinguishes participation from job-finding; also makes results comparable to Harrington–Kahn and Cortes–Forsythe, which are employment papers.

### T2.3 Rebuild the robustness table
Drop the duplicated married/single columns (they're Table 2 cols 3–4). New columns: age 25–50; true-childless control; employment outcome; child<6 treatment (YNGCH ≤ 5); excluding 2020. Five real checks, all ≤3 lines of code each.

### T2.4 "Single" → "Non-married" + MARST=2 decision
Rename column; either exclude MARST ∈ {2,9} or say they're included. Add one sentence explaining single mothers' higher baseline LFP.

### T2.5 Triple-difference mechanism
`lfp ~ has_young_child*recovery*college + all lower-order + AGE | statefip_f + date` (or full phase set). One regression; directly tests whether the maternal recovery is larger for college women *within one specification*.

### T2.6 Baseline spec on 2018–2022 window
So the pre-COVID-treatment comparison (+0.036 vs +0.016) decomposes window vs definition. One regression, one row in the endogeneity table.

### T2.7 Wild-cluster bootstrap for headline coefficients
`fwildclusterboot::boottest()` on β_recovery in the main and married specs. Appendix note.

## Tier 3 — nice to have

- Age-bin×date FEs (`| statefip_f + date^cut(AGE, breaks=...)`) — strongest composition control; report as spec curve entry.
- Education×date FEs — tests whether education-group trends absorb the recovery (demanding; the college split suggests it won't survive fully absorbed, and that's fine to show).
- Race/ethnicity heterogeneity (RACE, HISPAN in extract, unused).
- Event studies by married/college subgroup (visual versions of the heterogeneity).
- Binned event-study endpoints.
- WFH threshold sensitivity (0.4/0.6) footnote.
- Mechanism conceptual figure (the mermaid sketch in the prompt, redrawn in TikZ) — only if space allows.
- New IPUMS pull back to 2015 for a real placebo window; and CPS rotation-group linking for flows (future-work paragraph as is).

## Suggested Tier-1 execution order (one day)

1. Morning: T1.4 (rerun mechanism script), T1.1 code (two regressions), T2.2/T2.3 regressions (they share the same session — data loads once).
2. Afternoon: T1.2 (joint F-test + placebo rewrite), T1.3 (telework extensive margin).
3. Evening: T1.5 language pass through `paper.tex`, update all table notes, recompile.
