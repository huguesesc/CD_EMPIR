# 01 — Executive Audit

## Overall judgement

This is a good student/early-research paper with a genuinely interesting finding, clean reproducible code, and unusually honest limitation sections — undermined by **one systematic labelling error, one factual misdescription of a test, one suppressed result, and one number that doesn't match the code output**. All four are fixable within days. After the fixes, the right framing is: *a well-documented descriptive-to-moderately-causal finding of partial, unequal within-female convergence in LFP through 2024*, not airtight causal identification.

The prior deep-research assessment supplied in the prompt is broadly right, but it missed the three most concrete problems (placebo window misdescription, suppressed telework result, validation-stat mismatch) and it *overstates* the placebo threat — the placebo as implemented is too weak to be evidence either way (see 02 §3).

## Strongest contributions (defensible as-is)

1. **Temporal coverage through Dec 2024** — 84 monthly waves; the 2022–2024 recovery window genuinely extends past Albanesi–Kim (2020 data), Cortes–Forsythe (2021), Bluedorn et al. Claim it as "extends the evidence," not "first systematic measurement" (unverifiable and probably false by March 2026 — Harrington & Kahn 2025 already study WFH and the motherhood penalty).
2. **The within-female design** — mothers vs. women without young children nets out gender-level sector shocks. Conceptually sound, precedented (Kleven et al.; Furman et al.).
3. **The distributional finding** — recovery +3.1pp for married mothers, ≈0/negative for single mothers; +3.8pp college vs 0.0 non-college. This is the paper's best asset and matches external evidence (Hansen et al. 2024; Harrington–Kahn 2025).
4. **Event study** — 27 pre-months clustering near zero is real identification evidence (verify with a joint F-test, not just visually).
5. **Transparency instinct** — the paper already flags the placebo problem, the compositional issue, and the repeated-cross-section limits. Rare and good. It just doesn't flag everything it should.

## Biggest risks (must fix before anyone referees this)

1. **"Childless women" is factually wrong.** NCHLT5=0 means *no own child under five in the household*. Verified in the data: **37.9% of the control group has own children at home** (24.9% with a child aged 5–17). The label appears in the abstract, every table, every figure, and the identification narrative. As written, a referee who checks the codebook concludes the authors don't know their own treatment variable. The comparison the paper actually estimates is "mothers of under-5s vs. all other women, including mothers of school-age children." That is a *defensible* comparison (school-age mothers arguably faced their own school-closure shock — which biases the acute estimate toward zero and should be discussed), but it must be named correctly, and a true-childless robustness (NCHILD=0, in the data, unused) must be added. Encouragingly, **my raw check suggests the headline survives**: post-minus-pre LFP is +1.34pp for treated vs +0.21pp for true-childless vs +0.09pp for older-child-only women.
2. **The placebo description is factually false.** Paper: "sample restricted to 2016–2019 … a short four-year series." The extract starts January 2018. The `YEAR >= 2016` filter is vacuous; the placebo N (889,523) is exactly the count of women 18–64 in 2018–2019. The real design compares fake-post periods against a **three-month baseline (Jan–Mar 2018)**. Both the paper's description and its self-defense are wrong — and the test itself is nearly uninformative (either direction). Replace it; don't defend it.
3. **A suppressed negative mechanism result.** `mechanism_wfh.R` runs a direct telework test the paper never mentions: among employed women Oct 2022–Dec 2024, mothers do **fewer** telework hours (−0.38, se 0.19, p<0.05). It survives only as an HTML footnote. Meanwhile the conclusion claims the college/non-college gap "tracks WFH feasibility directly and cannot be explained by aggregate trends or selection." If a referee finds that script, the paper's credibility is gone. The fix is favourable, though: the suppressed result is the *intensive* margin among teleworkers; on the **extensive margin (verified in the data) employed mothers are MORE likely to telework: 25.4% vs 22.0%, and +3.1pp within college women**. Report both, framed honestly.
4. **The WFH validation statistic doesn't match the code.** ~~Paper 50.9%/33.3% vs script 47.5%/29.8%.~~ **RESOLVED (2026-07-06 rerun): the paper's 50.9%/33.3% reproduces exactly.** The 47.5/29.8 figures are stale hardcoded strings in `mechanism_wfh.R`'s comments/table notes, not computed output. Downgraded to "stale code comments."

## Is the main claim credible?

**Directionally yes, at moderated strength.** The recovery-phase relative gain for mothers of young children is visible in raw weighted means, survives FEs, appears robust in a quick check against a true-childless control, is absent for fathers, and concentrates exactly where a flexibility story predicts. What is *not* established: that it is a causal effect of remote-work normalisation, that composition (fertility timing, marriage, aging-out) is fully handled, or that individual women re-entered (repeated cross-section). Frame as group-level differential trends consistent with a flexibility channel.

## Is the mechanism credible?

As *triangulation*, yes: education-split DiD + extensive-margin telework gap + external evidence (Harrington–Kahn; Hansen et al.; Alon et al. 2022) all point the same way. As *proof*, no: education is a coarse proxy, occupation is unobserved for NILF women, and the intensive-margin telework result runs the other way. Say "consistent with"; delete "directly," "confirms," "cannot be explained by," "ruled out."

## What must change before submission (ranked)

1. Rename the control group everywhere; add true-childless and older-child-control robustness (Tier 1, ~1 day with code already 90% written).
2. Correct the placebo text; replace the test with a joint pre-trend F-test on event-study leads + multiple fake cutoffs (Tier 1).
3. Report the telework results (both margins) transparently in the mechanism section (Tier 1).
4. ~~Reconcile the 50.9/33.3 vs 47.5/29.8 numbers~~ DONE — rerun confirms the paper (50.9/33.3); the stale strings are in the script, not the paper.
5. Language pass to remove overclaims (Tier 1, hours — table in 04).
6. Age-restricted robustness (25–50) + employment outcome + "Single"→"Non-married" label fix (Tier 2).
7. Replace the padded robustness table (its cols 2–3 duplicate Table 2 cols 3–4 — same regressions in code) with real checks (Tier 2).
