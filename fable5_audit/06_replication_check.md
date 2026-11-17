# 06 — Replication Check

R is not installed on this machine, so full regression replication was not run. All checks below were computed directly on the raw extract in Python (pandas), replicating the scripts' sample construction exactly (SEX==2, AGE 18–64, WTFINL>0, `lfp = WKSTAT ∈ {11–42, 50, 60}`), plus paper-vs-generated-output comparisons. Scripts used: scratchpad `data_audit.py`, `telwrk_check.py` (session-local).

## Sample construction — matches

| Quantity | Paper | Reproduced | Match |
|---|---|---|---|
| Total extract rows | — | 9,063,127 | — |
| Women 18–64 | 2,722,823 | 2,722,823 | ✔ |
| Dropped (WTFINL ≤ 0) | 3,611 | 3,611 | ✔ |
| Regression sample | 2,719,212 | 2,719,212 | ✔ |
| Extract coverage | Jan 2018–Dec 2024 | YEAR ∈ [2018, 2024] | ✔ |

## Summary statistics (Table 1 vs `summary_stats.csv` vs raw) — match

Paper Table 1 = generated `summary_stats.csv` exactly (all N, LFP, age, married shares). Raw recomputation of weighted LFP levels also consistent (e.g., treated pre 65.59%, post 66.93%).

## Regression tables (paper vs generated .tex/.html) — match

Spot-checked all coefficients/SEs of: main table (4 columns), mechanism table (2 columns), endogeneity table (3 columns), robustness table. Paper transcriptions match generated outputs. Robustness columns 2–3 are the identical regressions as main columns 3–4 (same point estimates, SEs, N — and same `feols` calls in code).

## Mismatches found

| # | Item | Paper | Code / data truth |
|---|---|---|---|
| 1 | Placebo sample window | "restricted to 2016–2019", "four-year series" | Extract starts 2018-01 → actual window 2018–2019. Women 18–64 in 2018–2019 = **889,523 = exactly the paper's placebo N**. Fake-shock baseline = Jan–Mar 2018 only (3 months). |
| 2 | WFH proxy validation | "50.9% … vs 33.3%" | ~~Initially flagged as unreproducible~~ **RESOLVED 2026-07-06: rerunning the computation reproduces the paper's 50.9%/33.3% exactly.** The stale numbers (47.5/29.8) are hardcoded strings in `mechanism_wfh.R`'s comments and table-note text, not computed output. The paper is correct; the script footnotes are stale. |
| 3 | Control group label | "childless women" | NCHLT5=0 = no own child <5 (codebook p.14). Weighted **37.9%** of control has own children in household; **24.9%** youngest aged 5–17. |
| 4 | "Single mothers" definition | MARST ∈ {3,4,5,6} (§3.3) | Heterogeneity regressions use `married==0` → includes MARST=2 (married, spouse absent). |
| 5 | Unreported result | — (mechanism §7 reports education split only) | `mechanism_wfh.R` Test 2: telework hours, employed women 2022+, mothers coefficient **−0.3802 (se 0.1882)**, p<0.05 — in generated HTML note only, absent from paper. |
| 6 | TELWRKHR availability | script comment: "available from 2022" | Valid values only from **Oct 2022** (all-NaN Jan–Sep 2022 and earlier; 997/999 = NIU). The R `YEAR>=2022` filter is rescued by `!is.na(telework)`, so the estimation sample is correct, but the description isn't. |

## New numbers computed for the audit (weighted, women 18–64, WTFINL>0)

**Control decomposition and raw DiD sense check** (pre = Jan 2018–Mar 2020; post = Apr 2020–Dec 2024):

| Group | LFP pre | LFP post | Δ |
|---|---|---|---|
| Mothers, child <5 (treated) | 65.59% | 66.93% | **+1.34pp** |
| True childless (NCHILD=0) | 69.92% | 70.13% | +0.21pp |
| Older-child-only (NCHLT5=0, NCHILD>0) | 74.31% | 74.40% | +0.09pp |

Raw DiD vs true childless = +1.13pp; vs older-child-only = +1.25pp → the headline direction survives control-group redefinition in raw means. (Regression versions still to be run — see 05.)

**Telework, employed women, Oct 2022–Dec 2024** (n = 121,704 with valid TELWRKHR — teleworkers only for hours; full employed sample for the any-telework margin):

| Margin | Mothers <5 | Women w/o child <5 | Gap |
|---|---|---|---|
| Any telework (share of employed) | 25.40% | 21.97% | **+3.4pp** |
| — within college (EDUC≥111) | 36.82% | 33.73% | +3.1pp |
| — within non-college | 13.45% | 12.38% | +1.1pp |
| Hours \| teleworking (raw) | 27.23 | 28.10 | −0.87 |

**WKSTAT codes present in data**: 11,12,13,14,15,21,22,41,42,50,60,99 — all covered by the scripts' mapping; codebook category headers 10/20/40 do not occur. `lfp` construction verified correct. EDUC has no 0/1/999 values in the female sample.
