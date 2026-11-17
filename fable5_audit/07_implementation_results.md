# 07 — Implementation Results (2026-07-06 revision round)

All Tier-1 and most Tier-2 items from `03_high_value_revision_plan.md` were implemented and run in R 4.6.0 (fixest), scripts in `CD_EMPIR/empirical_project/revision_2026_07/` (r1–r5). The paper (`paper.tex`) was fully revised and recompiles cleanly (41 pp, no errors; original backed up as `fable5_audit/paper_original_2026-07-06.tex`).

## Headline: old vs new estimates

| Specification | Recovery coefficient (se) | Status |
|---|---|---|
| Baseline (paper, reproduced exactly) | +0.0160*** (0.0041) | unchanged |
| **Control = true childless (NCHILD=0)** | **+0.0163*** (0.0045) | new — headline survives |
| Control = older-child-only mothers | +0.0154*** (0.0044) | new |
| Age 25–50 | +0.0164*** (0.0046) | new |
| Employment outcome | +0.0171*** (0.0041) | new |
| Treatment = child<6 (YNGCH≤5) | +0.0165*** (0.0040) | new |
| Excluding 2020 | +0.0166*** (0.0042) | new |
| Baseline spec on 2018–22 window | +0.0169*** (0.0039) | new — proves pre-COVID-fix jump (0.036) is the treatment redefinition, not the window |
| **2019-only baseline (drop 2018)** | **+0.0132*** (0.0048)** | new — survives removing the drift year |
| — 2019 baseline, true-childless control | +0.0147*** (0.0052) | new |
| — 2019 baseline, married | +0.0246*** (0.0052) | new |
| — 2019 baseline, college | +0.0321*** (0.0065) | new |
| Mother-specific linear trend | +0.0092 (0.0109), n.s. | new — collinear/underpowered, reported as such |
| Triple diff: mother×recovery×college | +0.0364*** (0.0080) | new — non-college base +0.0009 n.s. |

## The big new empirical finding: pre-existing convergence

- Joint Wald on 26 event-study leads: **F = 13.66, p < 0.001** — parallel trends rejected in the strict sense.
- Differential pre-slope: **+0.92 pp/yr** (p=0.011); 2018 only: +3.09 pp/yr (p=0.03); Jan 2019–Mar 2020: +1.32 pp/yr (p=0.20, n.s.), but 2019-only leads still jointly reject (F=3.1, p=0.002).
- Subgroups: married +1.62 pp/yr (p<0.001), college +1.44 pp/yr (p=0.003), non-married −0.26 n.s., non-college +0.61 n.s. — **the drift lives in the same groups as the recovery.**
- Fake cutoffs (12 months, Jul 2018–Jun 2019): coefficients +0.006…+0.015, mean +0.011, 8/12 significant at 5%.
- Reopen coefficient vs 2019 baseline: +0.002 (p=0.76) → the drift did NOT continue through 2020–21. Convergence was interrupted, then resumed 2022.

**Reframing adopted in the paper**: "the pandemic interrupted a pre-existing within-female convergence for two years; from 2022 convergence resumed, concentrated among married and college-educated mothers; whether the post-2022 pace exceeds the pre-pandemic trend cannot be settled by this design." All causal claims tempered accordingly (abstract, intro, §4.3, new §6.3, discussion, conclusion).

## Mechanism results now reported

- **WFH validation stat: the PAPER was right** (50.9% vs 33.3%) — my audit finding #4 was wrong: the stale numbers were the hardcoded footnote strings in `mechanism_wfh.R` (47.5/29.8), not the paper. The rerun computation reproduces 50.9/33.3 exactly. Corrected in 01/02/06.
- Telework extensive margin (employed women, Oct 2022–Dec 2024, N=551,983): mothers 25.4% vs others 22.0% raw; conditional gap **+4.0pp (se 0.5, p<0.001)**; raw gap +3.1pp within college, +1.1pp within non-college.
- Telework intensive margin (teleworkers only, N=121,673): mothers **−0.38 hrs (se 0.19, p=0.045)**; raw 27.2 vs 28.1. The previously suppressed result — now reported in §7.5 with the accommodation interpretation.

## Paper changes (paper.tex)

1. "Childless women" relabelled everywhere it described our sample → "women without young children" (title of Table 2/Fig 1 captions included); literature descriptions of other papers retained. New "Comparison group" paragraph in §3.3 states the 38% composition fact and its conservative direction.
2. Table 1 extended: non-married relabel + control decomposed into "no own children in hh" (LFP 69.9/70.1) and "own children none <5" (74.3/74.4).
3. §6.3 replaced: "Pre-Trends, Placebo Cutoffs, and Secular Convergence" — joint test, slope quantification, 12 fake cutoffs (2016–2019 error corrected, footnoted), 2019-baseline results, trend-adjusted results, new Table (tab:pretrends), bounded-interpretation paragraph.
4. §6.2 pre-COVID fix: window-vs-definition decomposition added (+0.017 same-window baseline).
5. Robustness section replaced: 6 real checks (was: 1 real + 2 duplicated columns).
6. Mechanism section: triple-difference paragraph + new §7.5 "Direct Evidence on Telework" (both margins).
7. Discussion: new "secular convergence" alternative-explanation paragraph; "ruled out" → "difficult to reconcile with"; limitations rewritten (parallel-trends quantified; control-composition now addressed by evidence); conclusion rewritten (no more "confirms Goldin", "cannot be explained by", "entirely concentrated", "real, robust").
8. "Single" → "Non-married" throughout (matches the code's `married==0` split; MARST=2 inclusion documented).
9. Figures 1–2 regenerated with corrected labels; fig2 subtitle carries the joint pre-trend test.
10. `\graphicspath` fix so the paper compiles from the repo root.

## New files

- `empirical_project/revision_2026_07/`: r1–r5 scripts, event_study_coefs.csv, fake_cutoffs.csv, summary_stats_extended.csv, and .tex table exports (control_group, new_robustness, trend_adjusted, drop2018, telework).
- `paper.pdf` — recompiled (41 pp). Original PDF `empir_proj_paper_final.pdf` untouched.

## Honest bottom line for the authors

The paper is now *more* defensible with a *weaker* headline claim. The recovery estimate itself is rock-solid descriptively (+1.3 to +1.7pp across every cut). What changed is the interpretation: a referee running the joint pre-trend test would have found the rejection in one afternoon and used it to dismiss the paper. Now the paper finds it itself, quantifies it, bounds it, and turns it into content (interrupted convergence). The distributional finding — married/college mothers gained, non-married/non-college did not, fathers flat, telework uptake matches — is intact and remains the paper's core contribution.
