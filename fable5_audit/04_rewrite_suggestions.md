# 04 — Paste-Ready Rewrite Suggestions

Numbers in brackets ⟨⟩ must be updated after the Tier-1 reruns (control-group robustness, telework extensive margin).

## 1. Revised abstract

> Using 84 monthly waves of IPUMS CPS data covering 2.7 million women aged 18--64 in the United States (2018--2024), we ask whether the COVID-19 ``she-cession'' persisted into the post-pandemic period. A phase-separated difference-in-differences design compares labour force participation (LFP) of mothers with children under five to women without young children across the acute shock (2020), the reopening (2021), and the recovery (2022--2024). Within the female population, the two groups were hit roughly equally in 2020 once aggregate trends are absorbed: the acute she-cession was primarily a women-versus-men phenomenon driven by sector composition rather than a within-female, young-child phenomenon. By the recovery phase, mothers of young children had gained 1.6 percentage points of LFP relative to the comparison group ($p<0.01$), narrowing roughly one quarter of the pre-existing participation gap. This partial convergence was concentrated among married mothers ($+3.1$ pp) and college-educated mothers ($+3.8$ pp), with no significant improvement for non-married or non-college mothers; a parallel analysis of fathers shows no corresponding effects. The timing and subgroup patterns are consistent with the normalisation of remote and flexible work predicted by \citet{goldin2022}, although the mechanism evidence is indirect and the estimates are best read as group-level differential trends rather than individual re-entry effects.

Changes: "childless women" → "women without young children"; "concentrated **entirely**" → "concentrated"; "first systematic measurement … through 2024" → deleted (or: "extending systematic evidence through 2024"); added the identification caveat in the last clause; mechanism now "consistent with."

## 2. Control-group definition paragraph (new, for §3.3, after the Treatment paragraph)

> \paragraph{Comparison group.} The comparison group comprises women with no own child under age five in the household (NCHLT5 $=0$). We refer to them as \emph{women without young children} rather than ``childless women'': roughly 38 per cent of this group has own children in the household, just none under five (most commonly school-age children), and CPS own-child variables measure co-residence rather than lifetime fertility. This composition works against finding effects: mothers of school-age children were themselves exposed to school closures in 2020 and to flexible-work normalisation thereafter, so their presence in the comparison group attenuates the estimated differentials. Section~\ref{sec:robustness} shows the results are robust to restricting the comparison group to women with no own children in the household (NCHILD $=0$) and to women whose youngest child is 6--17. ⟨Update with actual estimates.⟩

## 3. Placebo discussion (§6.3, full replacement)

> \subsection{Pre-Trend Tests}
> Column~(2) of Table~\ref{tab:endogeneity} reports a placebo exercise that assigns a fake COVID shock to April 2018 and estimates the phase DiD on the pre-COVID sample. Because our extract begins in January 2018, this design compares fake post-periods against a reference window of only three months (January--March 2018), which makes it poorly suited to detecting differential trends: the resulting coefficients ($+0.011$ and $+0.015$) partly reflect seasonal differences between mothers and other women measured against a single first quarter. We therefore rely on two sharper tests. First, the event study in Figure~\ref{fig:eventstudy} provides 26 monthly lead coefficients over the full pre-period; a joint test of all leads fails to reject the null of no pre-trends ($F = ⟨\cdot⟩$, $p = ⟨\cdot⟩$). ⟨Run the joint test; if it rejects, report that honestly and discuss magnitudes.⟩ Second, ⟨if implemented⟩ assigning fake shocks to each month between July 2018 and June 2019 yields a distribution of fake recovery coefficients well below the actual estimate of $+0.016$. We conclude that the pre-period offers limited evidence of differential trends, while acknowledging that a 27-month window cannot rule out slow-moving secular convergence between the two groups.

(If the joint test *rejects*, the honest fallback: report it, attribute magnitude, and moderate the recovery claim accordingly — do not hide it.)

## 4. Mechanism section addition (§7, after the education-split results)

> \subsection{Direct Evidence on Telework}
> Beginning in October 2022, the CPS records hours worked from home (TELWRKHR), allowing a direct — though post-treatment and employed-only — look at telework by motherhood status. Among employed women from October 2022 to December 2024, ⟨25.4⟩ per cent of mothers with children under five teleworked in the survey week, compared with ⟨22.0⟩ per cent of women without young children; within college-educated women the gap is ⟨+3.1⟩ percentage points. Conditional on teleworking, mothers work slightly \emph{fewer} telework hours than other teleworking women ($-0.4$ hours, $p<0.05$), consistent with telework being used to accommodate caregiving rather than to extend hours. These comparisons are descriptive: they condition on employment, cover only the recovery period, and cannot speak to the counterfactual telework access of non-participating women. They are nonetheless consistent with the extensive-margin flexibility channel: mothers of young children are disproportionately likely to use remote work, and the LFP recovery is concentrated in the education group where remote work is most available.

## 5. Overclaim → safer wording table

| Location | Current wording | Problem | Safer wording |
|---|---|---|---|
| Abstract | "childless women" (and everywhere) | Factually wrong for 38% of group | "women without young children" |
| Abstract | "concentrated **entirely** in married mothers" | Non-married point estimate is −0.011 n.s., not zero; college split also matters | "concentrated among married mothers" |
| Abstract | "first systematic measurement of maternal LFP dynamics through 2024" | Unverifiable; H&K 2025 overlaps | "extends systematic evidence on maternal participation through 2024" |
| §1 | "no systematic empirical study had tested it" / §2 "No systematic empirical study has measured" | Same | "little systematic evidence existed" |
| §1 | "Our most credible and policy-relevant finding" | Informal self-grading | "The distributional finding is the most robust result" |
| §4.1 | "childless women of the same sex and **age bracket**" | Groups differ by 9.4 years mean age; only the 18–64 window is shared | "women without young children in the same 18--64 sample" |
| §4.1 | "must reflect something specific to having a young child" | Too strong given composition drift | "is attributable to factors specific to having a young child, under the identifying assumptions" |
| §8.1 | "Two alternative mechanisms are **ruled out** by the fathers' DiD" | Falsification is consistent-with, not ruling-out | "are difficult to reconcile with the fathers' results" |
| Conclusion | "The recovery **confirms** Goldin's prediction" | One study, moderate identification | "is consistent with Goldin's prediction" |
| Conclusion | "tracks WFH feasibility **directly** and **cannot be explained by** aggregate trends or selection" | Education proxy is indirect; telework hours result runs opposite | "aligns with WFH feasibility as proxied by education; aggregate trends are absorbed by design, though selection cannot be fully excluded" |
| Conclusion | "The convergence was real, robust, and deeply unequal" | Pre-Tier-1 reruns, "robust" is premature | "The convergence is statistically robust across specifications and deeply unequal" (after reruns) |
| §6.3 + table notes ×2 | "restricted to 2016–2019" / "four-year series" | Extract starts 2018 | See rewrite #3 |
| Tables 2,4 | column header "Single" | Includes MARST=2 (spouse absent) per code | "Non-married" |
| §7.3 / Table 5–6 notes | "50.9% … 33.3%" | Unreproducible; code says 47.5/29.8 | Use rerun values |

## 6. Revised limitations paragraph (replace §8.3 "Parallel trends" paragraph)

> \paragraph{Interpretation.} Because the CPS is a repeated cross-section and treatment status changes mechanically as children are born and age out, our estimates are group-level differential trends, not individual re-entry effects. The event-study leads support the parallel-trends assumption over the 27-month pre-period, but a window of this length cannot exclude slow-moving secular convergence between women with and without young children. The mechanism evidence — the education gradient and the post-2022 telework gap — is consistent with a flexibility channel but indirect: remote-work access is proxied or observed only for employed women. We therefore read the results as moderate evidence of a partial, unequal post-pandemic convergence rather than a precisely identified causal effect of remote work.
