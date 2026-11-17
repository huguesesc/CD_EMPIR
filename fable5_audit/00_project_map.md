# 00 — Project Map

Audit date: 2026-07-06. Auditor: Claude (Fable 5), file-grounded review with data verification in Python (no R available on this machine).

## Directory layout

```
CD_EMPIR/                          ← workspace root
├── fable5_shecession_audit_prompt.md   ← audit instructions (prior reviewer feedback)
├── fable5_audit/                       ← THIS audit workspace (new)
├── __MACOSX/                           ← macOS zip junk (deletable)
└── CD_EMPIR/                           ← the actual project
    ├── paper.tex                       ← LaTeX source, 1553 lines (latest, March 2026)
    ├── empir_proj_paper_final.pdf      ← compiled paper
    ├── .here                           ← R here() anchor
    ├── .claude/settings.local.json
    ├── data_empir/
    │   ├── cps_00012.csv.gz            ← IPUMS CPS extract, 146 MB gz, 9,063,127 rows,
    │   │                                  Jan 2018 – Dec 2024, 28 variables
    │   ├── IPUMSdataCODEBOOK_12.pdf    ← codebook for extract cps_00012 (32 pp)
    │   ├── occupations_workathome.csv  ← Dingel-Neiman (2020) teleworkability scores
    │   └── occupations_workathome.csv.zip  ← duplicate archive (deletable)
    └── empirical_project/
        ├── analysis.R                  ← main pipeline: cleaning, DiD, event study,
        │                                  robustness, placebo, figures, tables
        ├── endogeneity_checks.R        ← standalone rerun of sections 9–14
        ├── mechanism_wfh.R             ← WFH mechanism: DN validation, education split,
        │                                  TELWRKHR direct test
        ├── .Rhistory                   ← console history (deletable)
        └── output/
            ├── figures/  fig1_lfp_trends, fig2_event_study, fig3_composition_check (pdf+png)
            └── tables/   summary_stats.csv, main_regression_table, robustness_table,
                          endogeneity_table, mechanism_wfh_table (tex+html)
```

## What each piece does

- **paper.tex** — full paper: "After the She-Cession: Maternal Labour Force Participation following the COVID-19 Pandemic in the United States, 2018–2024" (Esclapez, Goossens, Hamimid, AMSE, March 2026). Tables are hand-transcribed into LaTeX from the modelsummary output (not `\input{}`), so paper numbers can drift from generated tables — and in one case do (see 06).
- **analysis.R** — reproducible end-to-end: loads extract, builds `lfp` (WKSTAT), `has_young_child` (NCHLT5>0), phase dummies, runs Models 1–3 (fixest LPM, WTFINL weights, state clusters), event study, robustness, pre-COVID-treatment fix, fathers DiD, placebo, composition figure, and a (broken) telework test superseded by mechanism_wfh.R.
- **endogeneity_checks.R** — same constructions, standalone; adds sanity-check printouts.
- **mechanism_wfh.R** — validates education as WFH proxy against Dingel-Neiman via an OCC2010→SOC2 crosswalk; runs the college/non-college split DiD; runs a direct TELWRKHR test (employed women, 2022+) **whose result is not reported in the paper** (see 02 §6).

## Reproducibility status

- Scripts use `here()` + the `.here` anchor → portable. Data and DN scores are present. Everything needed to re-run exists **except R is not installed on this machine** (Python was used for verification instead).
- No README, no session info, no package versions pinned. Minor.
- Figures and tables regenerate from code; the paper's LaTeX tables are manual transcriptions.

## Data facts verified directly against the extract

| Fact | Paper claim | Verified |
|---|---|---|
| Coverage | Jan 2018 – Dec 2024, 84 waves | ✔ YEAR ∈ [2018, 2024] |
| Women 18–64 | 2,722,823 | ✔ 2,722,823 |
| After dropping WTFINL ≤ 0 | 2,719,212 (−3,611) | ✔ 2,719,212 |
| Placebo sample "2016–2019" | N = 889,523 | ✖ data start 2018 → actual window **2018–2019 only**; N of women 18–64 in 2018–19 is exactly 889,523 |
| WKSTAT codes present | {11–42, 50, 60} = in LF; 99 = NILF | ✔ only codes 11,12,13,14,15,21,22,41,42,50,60,99 occur → `lfp` construction is correct |
| NCHLT5 meaning | (labelled "childless" when 0) | ✖ codebook p.14: "Number of own children under age 5 in hh"; 0 = "No children under age 5" — **not** childless |
| Control composition | — | 37.9% (weighted) of NCHLT5=0 women have own children in household (NCHILD>0); 24.9% have a child aged 5–17 |
| TELWRKHR availability | script says "from 2022" | ✖ question live **from Oct 2022** (all-NaN before); 997/999 = NIU; positive values = hours among teleworkers |

## Files needed for full replication that are missing

None for the main results. For extensions: nothing missing — NCHILD, YNGCH, ELDCH, RACE, HISPAN, MARST, IND1990, UHRSWORKT, NILFACT are all already in the extract and unused.

## Junk files identified (deletion candidates, pending owner OK)

- `__MACOSX/` (entire tree — AppleDouble resource forks from zip extraction)
- `.DS_Store` ×4 (root, CD_EMPIR/, data_empir/, empirical_project/, output/)
- `empirical_project/.Rhistory`
- `data_empir/occupations_workathome.csv.zip` (the extracted .csv sits next to it)
