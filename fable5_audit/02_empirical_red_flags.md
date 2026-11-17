# 02 — Empirical Red Flags (deep audit)

Everything below is verified against `paper.tex`, the three R scripts, the generated output tables, the IPUMS codebook PDF, and the raw extract itself (Python; see `06_replication_check.md` for numbers).

## 1. Treatment/control definition — the central problem

**Verified**: codebook p.14 — `NCHLT5` = "Number of own children under age 5 in hh"; 0 = "No children under age 5". In the actual control group (women 18–64, NCHLT5=0, WTFINL>0):

| Control-group composition (weighted) | Share |
|---|---|
| Truly no own children in household (NCHILD=0) | 62.1% |
| Own child(ren) in household, none under 5 | **37.9%** |
| — of which youngest aged 5–17 | 24.9% |
| — of which youngest 18+ still at home | ~13% |

Consequences:

- Every instance of "childless women" (abstract, §1, §3, §4, Tables 1–4, Figs 1–2 legends, conclusion) is technically false for over a third of the group. Also: "childless" here can't even be interpreted as "never had children" — CPS own-child variables are *household co-residence* measures, so empty-nest mothers count as "childless."
- The design comparison is actually **mothers of under-5s vs. all other women**. This is not fatal — but it changes interpretation: mothers of 5–17-year-olds were *themselves treated* by school closures (in the acute phase) and by remote-work normalisation (in recovery). Their presence in the control biases the acute and recovery coefficients **toward zero** — a conservative direction the paper could actually claim, once labelled honestly.
- Interesting verified fact for the reframing: LFP of older-child-only women (74.3%) is *higher* than that of truly childless women (69.9%). The "6pp motherhood gap" in Table 1 is specifically a *young-child* gap, and the true-childless comparison changes level framing.
- Raw-mean sense check (weighted, pre = Jan18–Mar20, post = Apr20–Dec24): treated +1.34pp, true-childless +0.21pp, older-child-only +0.09pp. **The headline direction survives control redefinition**; the regression versions need to be run.

Fix: relabel throughout ("women without young children" / "women without a child under five"); add robustness with (a) control = NCHILD=0, (b) control = youngest child 6–17, (c) treatment = child under 6 (YNGCH≤5) to align with BLS convention. All variables already in the extract.

## 2. Parallel trends

- The event study (Eq. 2, fig2) is the paper's best evidence and the spec is correctly implemented in `analysis.R` §7 (ref = March 2020, `i(rel_time, has_young_child, ref=-1)`, date FE absorb the mains). Two gaps: (i) no **joint F-test** of the 26 lead coefficients — visual flatness is asserted, not tested (`fixest::wald(es, "rel_time::-2[0-7]?")`-style, or linearHypothesis); (ii) with state clustering and 51 clusters, individual monthly CIs are fine but the joint test is what a referee will ask for.
- The claim in §4.1 that the control is "childless women of the same sex **and age bracket**" is misleading — the only age restriction is the shared 18–64 window; the groups differ by 9.4 years in mean age (32.8 vs 42.2) and age enters only **linearly**. Life-cycle LFP is not linear in age (childbearing dip, pre-retirement decline). An age-restricted sample (25–50) and/or age-bin×date FEs is the single most important specification robustness missing.

## 3. The placebo — misdescribed, and too weak to mean anything

**Verified**: the extract starts 2018-01. `dt_placebo <- dt[YEAR >= 2016 & YEAR <= 2019]` therefore selects **2018–2019 only**; the paper's placebo N (889,523) exactly equals women 18–64 in 2018–2019.

- The paper's text — "sample restricted to 2016–2019", "a short **four-year** series" — is factually wrong, twice (§6.3 and both table notes).
- As actually run, the placebo compares fake-acute (Apr–Dec 2018) and fake-recovery (2019) against a **January–March 2018 baseline**: three months, one quarter, prime seasonal-differential territory (mothers' LFP has different seasonality than other women's — school calendars, summer). Significant coefficients (+0.011*, +0.015**) off a 3-month Q1 baseline are close to uninterpretable — they neither validate nor damn the design.
- Consequently the prior assessment's "the placebo is a serious warning sign" is **overstated**, but so is any comfort: the paper currently *defends* itself with an incorrect description of its own test.

Fix (in order of value): (1) correct the description; (2) replace the placebo with a joint pre-trend test from the event study; (3) if a placebo is kept, use randomization-inference-style multiple fake cutoffs *within* 2018–2019 (e.g., every month Jul 2018–Jun 2019) and report the distribution of fake recovery coefficients against the real one; (4) ideally extend the extract back to 2015–2017 (a new IPUMS pull) so a real placebo window exists.

## 4. Fertility & composition

- Fig 3 (treated share 13.3%→12.2%) is consistent with baby bust + aging-out; good that it's shown. But the paper reads it as fertility only; **aging-out is mechanical** and continuous, and marriage-composition drift matters too (the treated group is 70% married; if marriage among young women declined over 2018–2024, the treated pool composition shifts toward positively-selected married mothers).
- Pre-COVID-treatment fix: correctly coded (`YNGCH<90 & YEAR−YNGCH<2020`), correctly restricted to ≤2022, and the paper's caveats (§6.2) are genuinely honest. Two residual problems: (i) YEAR−YNGCH mismeasures birth year by up to a year (survey month vs birthday) — harmless but worth a footnote; (ii) **the comparison of +0.036 (2018–22, redefined treatment) against +0.016 (2018–24, dynamic treatment) conflates window and definition**. The clean version: re-run the *baseline* dynamic-treatment spec on 2018–2022 as well, so the reader can decompose (same window, two definitions). The paper acknowledges this verbally; the extra column makes it quantitative.
- Note the pre-COVID-treatment control group also changes meaning: `pre_covid_child=0` includes current under-5 mothers whose children were born post-COVID. Fine as designed, but say so.

## 5. Repeated cross-section

Handled honestly in §8.3. One upgrade worth mentioning as future work only: CPS rotation groups allow month-to-month linking (the paper explicitly says it doesn't exploit this) — flows (NILF→E) for mothers vs others would directly test "re-entry." Not required for this paper.

## 6. The WFH mechanism — selective reporting must be fixed

- **Suppressed result (verified)**: `mechanism_wfh.R` Test 2 — TELWRKHR on employed women 2022+ — yields **mothers −0.38 hours (se 0.19, p<0.05)**; it appears only in the generated HTML table footnote and nowhere in the paper. Raw weighted gap −0.87 (27.23 vs 28.10 hours). The paper's conclusion meanwhile says the education gap "tracks WFH feasibility **directly**."
- **Context that rescues it (verified)**: TELWRKHR exists only from **Oct 2022** (not "2022"), 997/999 = NIU, and positive values exist only for teleworkers — so the test is *intensive-margin hours among teleworking employed women*. The **extensive margin favours the mechanism**: share of employed women teleworking, Oct 2022–Dec 2024 (weighted): mothers of under-5s **25.4%** vs others **22.0%**; within college +3.1pp (36.8 vs 33.7), within non-college +1.1pp (13.5 vs 12.4). Honest write-up: mothers are *more likely* to telework, concentrated among the college-educated — consistent with the mechanism — while doing slightly fewer telework hours conditional on teleworking; all descriptive, post-2022 only, employed-only selection.
- **Validation number mismatch — RESOLVED (2026-07-06 rerun)**: the paper's 50.9%/33.3% reproduces exactly from the actual computation. The 47.5%/29.8% figures are stale *hardcoded strings* in `mechanism_wfh.R`'s comments and modelsummary `notes` text (now corrected in the script). The paper was right all along.
- The OCC2010→SOC2 crosswalk in `mechanism_wfh.R` is a hand-rolled range map. Spot-checking the ranges against the 2010 Census occupation list, they are broadly right, but: 4700–4965→"41" (sales) is correct while 4300–4650→"39" (personal care) absorbs some recreation occupations; and `occ 1000–1240 → "17"` (architecture/engineering) exists in the crosswalk but SOC 17 is missing from the paper's Table 5 (which lists 22 groups; only 21 rows appear — check). Threshold ≥0.50 for "high-WFH" is arbitrary; a sensitivity footnote (0.4/0.6) costs one line of code.
- The education-split test's known weakness (each column has a different comparison group) is already acknowledged in the paper — good. A **triple difference** (mother × recovery × college, all lower-order terms, full sample) is the cleaner test and is one `feols` call.

## 7. Marital-status labelling inconsistency (paper vs code)

Paper §3.3: single mothers = MARST ∈ {3,4,5,6}. Code: the heterogeneity regressions split on `married == 0`, i.e. MARST ∈ {2,…,9} — **including "married, spouse absent" (MARST=2)** in the "Single" column. Verified small but real inconsistency between the stated and estimated samples. Rename column to "Non-married" and either state that spouse-absent women are included or exclude them. Also worth one sentence on why *single* mothers' baseline LFP (71.3%) exceeds married mothers' (63.0%) — necessity vs. secondary-earner margin — since Table 1 readers will trip on it.

## 8. Weights, clustering, inference

- WTFINL on basic monthly pooled cross-sections: appropriate; no normalisation needed for WLS coefficients. Fine.
- 51 state clusters: acceptable; add wild-cluster bootstrap p-values for the headline coefficients (fwildclusterboot) as an appendix line. The deeper issue — a single national shock means "clusters" don't deliver design-based inference for the *aggregate* phase effects — deserves one honest sentence; it is why the phase estimates should not be sold as precise.
- LPM is fine for this; no action.

## 9. Smaller items

- Robustness Table 4, columns 2–3 are the **same regressions** as Table 2, columns 3–4 (verified in code: identical `feols` calls). Presenting them as robustness pads the section. Replace with: age-restricted, true-childless control, employment outcome, child<6 threshold, excluding 2020.
- `analysis.R` §13 telework test is broken by design (interacts phases with an outcome that is NaN before Oct 2022); superseded by `mechanism_wfh.R` — delete or comment out to avoid confusing replicators.
- "The recovery confirms Goldin's prediction" (conclusion) + "first systematic measurement" (abstract) + "no existing paper covers 2022–2024" (§2/§3): soften; the last is already contradicted by Harrington & Kahn (2025) covering post-2022 outcomes for the closely-related employment margin.
- Event-study figure: consider binning endpoints (τ≤−24, τ≥48) and adding the joint pre-trend p-value to the note.
- Summary stats Table 1 matches `summary_stats.csv` exactly (verified) — good.
- Main, robustness, endogeneity, mechanism tables: paper coefficients match generated .tex outputs everywhere I compared (verified for main + mechanism + endogeneity) — the only mismatch found is the 50.9/33.3 validation stat.
