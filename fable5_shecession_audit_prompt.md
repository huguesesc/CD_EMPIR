# Prompt for Fable 5 Max: Full Audit and Improvement Plan for the She-Cession Paper

You are Fable 5 Max acting as a senior applied labour economist, empirical-methods referee, research designer, and careful writing editor. You have directory access to the project folder that contains the paper and possibly related LaTeX, data, scripts, figures, logs, notes, and outputs.

Your task is **not** to simply praise the paper or rewrite it mechanically. Your task is to understand the full project from the inside, independently audit it, challenge it, and propose the highest-value path to make it the best version it can realistically become.

The paper is currently titled approximately:

> *After the She-Cession: Maternal Labour Force Participation following the COVID-19 Pandemic in the United States, 2018–2024*

The core claim is roughly:

> Using IPUMS CPS monthly data from 2018–2024, the paper argues that mothers of young children gained labour-force participation relative to childless women in the 2022–2024 recovery period, especially married and college-educated mothers, while single and non-college mothers did not benefit. The interpretation is that the acute pandemic “she-cession” was more a women-versus-men phenomenon than a mothers-versus-childless-women phenomenon, and that post-pandemic remote/flexible work produced a partial, unequal “she-convergence.”

## Operating principles

1. **Read the actual files first.** Do not rely only on this prompt. Locate the paper PDF, LaTeX source if available, scripts, raw/clean data documentation, regression outputs, figure code, tables, and notes. Build your view from the files.

2. **Treat this prompt as prior feedback, not as truth.** Use it to guide what to check, but do not accept any claim without verifying it against the project files and, where relevant, external sources.

3. **Do not overwrite original files.** Create an audit workspace such as:

   ```text
   fable5_audit/
   ```

   Put all notes, proposed edits, rewritten passages, diagnostic plans, and generated outputs there unless explicitly instructed otherwise.

4. **Be blunt but constructive.** The goal is to improve the paper, not defend it. Separate what is strong, what is weak, what is fixable, and what would require more data or a redesigned identification strategy.

5. **Prioritize high-value changes.** The project probably cannot do everything. Identify the few changes that most improve credibility, clarity, and grade/publication potential.

6. **Distinguish writing problems from empirical problems.** A sentence can be rhetorically strong but statistically overclaimed. A result can be statistically interesting but narratively oversold. Track both.

7. **Flag any claim that exceeds the evidence.** Especially causal language, mechanism language, “first study” claims, “ruled out” claims, “proves,” “cannot be explained by,” or strong policy conclusions.

8. **If code/data are present, inspect them.** Check whether variable construction, sample restrictions, weights, clustering, treatment/control definitions, fixed effects, and table values match the paper. If the data are too large or inaccessible, still audit the scripts and outputs.

9. **Produce useful deliverables.** End with a concrete action plan, ranked tasks, and optionally draft text that could be pasted into the paper.

---

# Part 1 — Understand the current paper

Begin by producing a concise internal map of the project:

- What files exist in the directory?
- Which file appears to be the latest paper?
- Is there LaTeX source? Are tables generated manually or from code?
- Are regression scripts available? In R, Stata, Python, or something else?
- Are figures generated reproducibly?
- Are there raw CPS extracts, cleaned data, or only outputs?
- Is there a README or project log?
- Does the paper’s stated sample match the data/scripts?

Then summarize the paper in your own words:

- Research question.
- Treatment group.
- Control group.
- Outcome.
- Data source.
- Time window.
- Main empirical design.
- Main coefficients.
- Mechanism.
- Contribution.
- Limitations already acknowledged.

Use this as the baseline before giving criticism.

---

# Part 2 — Main prior assessment to evaluate

A previous deep-research assessment judged the paper as follows. Treat this as a prior reviewer-style read, not as final truth:

## Prior high-level judgement

The paper’s direction is plausible and interesting. It makes a potentially valuable contribution by extending evidence through 2024 and arguing that the dominant “she-cession” story changes when looking within women: mothers of young children do not appear to have durably fallen behind childless women; instead, they gained modestly in the recovery period. However, the evidence should probably be framed as **moderate causal evidence**, not airtight causal identification.

The strongest parts are:

- The topic is relevant and timely.
- The 2018–2024 CPS coverage is a real contribution.
- The phase-separated design is intuitive.
- The event-study figure appears to support pre-trends reasonably well.
- The married/single heterogeneity is substantively important.
- The college/non-college split is consistent with a WFH/flexibility mechanism.
- The fathers falsification helps show that the pattern is mother-specific.

The weakest parts are:

- The placebo test gives statistically significant fake effects, which is a serious warning sign.
- CPS basic monthly data are repeated cross-sections, not a panel, so the paper cannot directly show exit/re-entry by the same women.
- The treatment group is dynamic: women enter/exit “has child under five” as children are born and age out.
- Fertility endogeneity is only partially addressed; the pre-COVID treatment fix only covers an earlier/shorter window.
- The childless-women control group is very heterogeneous: it includes women too young, too old, or otherwise structurally different from mothers with young children.
- Remote-work exposure is not directly observed for non-employed/NILF women, so the mechanism test relies on education as a proxy.
- Some language may overclaim causal certainty, “ruling out,” and “first systematic measurement.”

Your job is to verify, nuance, correct, or reject this prior view.

---

# Part 3 — Specific paper elements to inspect

## 3.1 Title and abstract

Audit whether the title and abstract are accurate and appropriately cautious.

Check whether the abstract currently says something like:

- 84 monthly waves.
- 2.7 million women aged 18–64.
- Mothers with children under five versus childless women.
- Acute shock, reopening, recovery phases.
- Mothers and childless women hit roughly equally in 2020.
- Recovery: mothers gained 1.6 pp relative to childless women.
- Married mothers +3.1 pp; single mothers no significant improvement.
- Fathers zero effects.
- First systematic measurement through 2024.
- Evidence on Goldin’s predicted recovery.

Evaluate:

- Is the abstract too confident?
- Should it say “consistent with” rather than “driven by”?
- Should it explicitly mention the placebo issue?
- Should the “first systematic measurement” claim be softened unless verified by literature search?
- Does the abstract distinguish LFP from employment correctly?
- Does it overstate the mechanism?

Suggested direction: keep the abstract ambitious but less causal. Make sure the wording is defensible if a professor/referee questions identification.

## 3.2 Introduction

Assess whether the introduction does four things cleanly:

1. Establishes the pandemic labour-market shock.
2. Explains the difference between women-versus-men she-cession and mothers-versus-childless-women within-female dynamics.
3. Defines the paper’s contribution through 2024.
4. Previews the unequal recovery mechanism.

Potential issue: the introduction may currently move too quickly from “remote work normalized” to “this caused maternal LFP recovery.” Consider recommending language such as:

> The timing and subgroup patterns are consistent with a flexibility mechanism, although the paper cannot directly observe remote-work uptake among non-employed women.

Look for sentences that should be softened:

- “This paper fills that gap” — okay, but verify.
- “Most credible and policy-relevant finding” — perhaps okay but informal.
- “Entirely concentrated” — only if coefficients and subgroup comparison justify it.
- “Operating through remote work” — perhaps should become “consistent with remote work.”

## 3.3 Literature review

Audit whether the literature review is complete and accurate. It currently seems to cover:

- Alon et al. 2020 / 2022 on she-cession.
- Albanesi and Kim 2021.
- Cortes and Forsythe 2023.
- Collins et al. 2021.
- Bluedorn et al. 2021.
- Goldin 2014, 2022.
- Dingel and Neiman 2020.
- Mongey et al. 2021.
- Harrington and Kahn 2025.
- Hansen et al. 2024.
- Kleven et al. 2019.

Tasks:

- Verify all citations exist and are represented accurately.
- Check whether any 2024–2026 papers should be added.
- Check whether “no existing paper covers 2022–2024” is still true or should be softened.
- Check whether labour-force participation versus employment distinctions in cited papers are clear.
- Identify whether the paper should mention childcare cost/supply literature more explicitly.
- Identify whether “remote work and motherhood penalty” literature should be separated from “COVID gender shock” literature.

External source leads to verify:

- BLS Employment Characteristics of Families 2025: official benchmark showing mothers with children under six still have lower LFP than mothers with older children.
  URL: https://www.bls.gov/news.release/famee.nr0.htm
- BLS American Time Use Survey 2025: official evidence on persistence and education-skew of working from home.
  URL: https://www.bls.gov/news.release/atus.nr0.htm
- Harrington and Kahn 2025 NBER Working Paper 34147: *Has the Rise of Work from Home Reduced the Motherhood Penalty in the Labor Market?*
  URL: https://www.nber.org/papers/w34147
- Di Filippo, Escobar, and Facal 2025: *Remote Work and Women’s Labor Supply: The New Gender Division at Home*.
  URL: https://arxiv.org/abs/2508.08184

Do not add sources just to inflate the bibliography. Add only if they materially improve the argument.

## 3.4 Data section

Check all data claims:

- IPUMS CPS version.
- Monthly extract coverage.
- January 2018–December 2024.
- Women aged 18–64.
- Number of observations: 2,722,823 before dropping zero weights; 2,719,212 regression sample.
- 51 states including DC.
- WTFINL weights.
- Outcome LFP from WKSTAT values.
- Treatment from NCHLT5 > 0.
- Education fixed effects from EDUC.
- State fixed effects from STATEFIP.
- Year-month fixed effects.
- Marital status from MARST.
- Pre-COVID child proxy from YNGCH.

Potential issues to audit:

1. **LFP construction from WKSTAT.** Verify that the WKSTAT categories are mapped correctly. Consider whether LABFORCE or EMPSTAT would be cleaner. If WKSTAT = 99 for NILF is correct, document it. If not, fix.

2. **Treatment definition.** NCHLT5 > 0 identifies own children under 5 in household. Confirm exactly what IPUMS means by “own children” and whether it excludes step/adopted/foster or non-resident children.

3. **Control group.** “Childless women” defined as NCHLT5 = 0 may not actually mean childless; it means no own child under 5. Women with older children may be in the control group unless the variable is being used differently. This is critical.

   Important: Audit whether the paper’s “childless women” label is technically correct. If NCHLT5 = 0 includes mothers with children older than five, then calling them childless is wrong and potentially serious. The control group would be “women without a child under five,” not childless women. This could materially change the framing. Check the variable carefully.

   If the control group is not truly childless, propose a corrected label and perhaps robustness using women with no own children at all if the data allow it.

4. **Age range.** Women 18–64 is broad. The paper already acknowledges control heterogeneity. Strongly consider recommending an age-restricted robustness check, e.g. 25–50, 25–54, or 20–45.

5. **Weights.** Check whether using WTFINL is appropriate for basic monthly CPS. Confirm whether repeated monthly pooled data need normalization of weights. Usually scaling weights does not change coefficient estimates in WLS but can affect interpretation. Flag if relevant.

6. **Clustering.** State-clustered SEs with 51 clusters may be acceptable, but consider whether wild cluster bootstrap or robust checks would be better. Also assess whether clustering by state is theoretically right given monthly repeated cross-sections and national shock; maybe state and time two-way clustering would be ideal, but year-month fixed effects may complicate. Provide a practical recommendation.

## 3.5 Summary statistics and descriptive figures

The paper has a data filtering diagram and multiple figures/tables. Audit both the numbers and presentation.

### Figure 1: Data filtering

Check whether it clearly shows:

- Raw IPUMS CPS extract.
- Restriction to women.
- Restriction to age 18–64.
- Dropping zero survey weights.
- Regression sample.
- Treatment/control split.

Potential issue: if “control = NCHLT5 = 0” is not truly childless, Figure 1 should not say “childless women.”

### Table 1: Summary statistics

Current key statistics appear to be:

- All women 18–64: pre LFP 70.8%, post LFP 71.1%.
- Mothers child <5: pre 65.6%, post 66.9%, age 32.8, married 69.7%.
- Married mothers: pre 63.0%, post 65.8%.
- Single mothers: pre 71.3%, post 69.5%.
- Childless/no-young-child women: pre 71.6%, post 71.7%, age 42.2, married 46.7%.

Tasks:

- Verify whether these are weighted correctly.
- Clarify whether post-COVID = Apr 2020–Dec 2024.
- Add additional columns if useful: education, college share, race, state distribution, occupation/WFH proxy if possible.
- Consider whether “single mothers” having higher pre-COVID LFP than married mothers is intuitive and should be explained carefully.
- Consider whether the summary table should include women with older children separately if control group is broad.

### Figure 2: Monthly LFP, mothers vs control

Prior feedback: visually, the pre-period gap appears fairly stable; both groups fall sharply in April 2020; convergence becomes visible around 2022.

Tasks:

- Check whether y-axis scaling exaggerates or hides effects.
- Add confidence bands or smoothing? Maybe not necessary.
- Consider changing labels to “Mothers with child <5” and “Women without child <5” if relevant.
- If possible, add a version splitting married/single or college/non-college to visually preview heterogeneity.

### Figure 3: Event study

Prior feedback: event-study pre-period coefficients cluster around zero; post-2022 coefficients turn positive. This is one of the paper’s strongest identification visuals.

Tasks:

- Verify the event-study specification.
- Confirm reference month is March 2020.
- Check omitted category and interpretation.
- Check whether confidence intervals are appropriate with state clustering.
- Assess whether pre-trend coefficients are jointly insignificant, not only visually flat.
- Recommend a formal pre-trend joint F-test if not already included.
- Consider adding a version with binned endpoints to reduce noise.
- Check if the event-study graph visually conflicts with the placebo result.

### Figure 4: Share of women with child under 5

Prior feedback: the figure shows a visible decline in the treated share after 2020, consistent with fertility/composition concerns.

Tasks:

- Verify whether this is a sample-composition figure or an actual fertility trend proxy.
- Avoid overinterpreting it as direct evidence of baby bust without care.
- Consider whether the declining treated share through 2024 makes the treatment group increasingly selected.
- Recommend adding a short paragraph: this is a reason to interpret recovery estimates cautiously.

### Table 2: Main DiD results

Current results appear to include:

- Simple DiD: Mothers × Post-COVID = +0.013***.
- Phase DiD: acute +0.011*, reopen +0.005, recovery +0.016***.
- Married: acute +0.027***, reopen +0.022***, recovery +0.031***.
- Single/non-married: acute -0.019*, reopen -0.029***, recovery -0.011 not significant.

Tasks:

- Verify that columns are comparable.
- Confirm whether “single” actually means non-married, and if so label it “non-married” unless single/widowed/divorced/separated are separated.
- Check whether the base “Mothers” coefficient differs by group and whether it is interpreted correctly.
- Consider adding p-values or confidence intervals.
- Consider adding mean dependent variable in pre-period for interpretation.
- Consider whether fixed effects labels should include education FE explicitly.
- Consider table notes explaining percentage-point interpretation.

### Table 3 / Table 8: Endogeneity checks

Current results:

- Pre-COVID treatment acute +0.014***, reopen +0.022***, recovery Jan–Dec 2022 +0.036***.
- Placebo fake 2018 acute +0.011*, fake recovery +0.015**.
- Fathers DiD acute ~0, reopen ~0, recovery -0.006*.

Prior feedback: this is a mixed table. The pre-COVID treatment fix is reassuring directionally, but the placebo test is a real concern. The fathers test helps.

Tasks:

- Verify pre-COVID child construction from YNGCH. Is `YEAR - YNGCH < 2020` precise enough? If child age is interval-coded or if survey month matters, there may be measurement error.
- Explain why the pre-COVID treatment fix only covers 2022 recovery, not 2023–2024.
- Do not overclaim that fertility endogeneity is solved.
- Treat placebo significance seriously. Consider alternative placebo specifications:
  - multiple fake cutoffs, not only April 2018;
  - 2017/2018/2019 if data are available;
  - randomization inference over fake cutoff months;
  - pre-trend joint test from event study;
  - placebo using older-child mothers if possible;
  - placebo using men/fathers as currently done.
- Consider moving the placebo discussion earlier or making it more transparent.
- Improve language from “real limitation” to a precise interpretation: placebo suggests potential secular differential trends or compositional drift around motherhood status.

### Table 4: Robustness checks

Current results:

- Narrow 2019–2022: recovery +0.014***.
- Married women full period: recovery +0.031***.
- Single women full period: recovery -0.011, not significant.

Tasks:

- Note that columns 2 and 3 seem to repeat Table 2 columns 3 and 4; if so, do not present as a new robustness unless necessary.
- Better robustness checks would be more valuable:
  - age restricted 25–50 or 25–54;
  - no-young-child mothers vs childless women separately;
  - excluding women over 55;
  - alternative treatment: youngest child under 6 or under 3 if available;
  - employment outcome instead of LFP;
  - hours worked if available;
  - occupation/industry controls for employed sample, interpreted cautiously;
  - state-specific linear trends;
  - race/education interactions;
  - excluding 2020 entirely and focusing recovery only.

### Table 5 and Table 6: WFH mechanism

Current mechanism test:

- Dingel-Neiman WFH feasibility scores are mapped to SOC major groups.
- Occupation is only observed for employed women, so the paper uses college education as a full-sample proxy for WFH feasibility.
- Validation: 50.9% of high-WFH occupation workers are college-educated vs 33.3% of low-WFH occupation workers.
- College women: recovery +0.038***.
- Non-college women: recovery +0.000.

Prior feedback: mechanism is plausible and externally consistent, but indirect.

Tasks:

- Verify the OCC2010-to-SOC crosswalk. This is a fragile part.
- Check whether high-WFH threshold >= 0.50 is arbitrary; test sensitivity if possible.
- Confirm the validation statistic is computed correctly and only among employed women.
- Consider whether college education is too broad a proxy: some college jobs are not WFH, some non-college jobs are WFH.
- Consider adding a direct employed-only mechanism test as a supplement, clearly noting selection.
- Consider using industry or occupation of last job if CPS has any information for unemployed/NILF people. Verify IPUMS variables.
- Consider interacting treatment with both college and marital status: are the gains really “married college mothers,” or do college single mothers benefit too?
- Consider whether the mechanism is actually “schedule flexibility” rather than remote work narrowly.
- Strongly soften language such as “tracks WFH feasibility directly” unless direct WFH is measured.

---

# Part 4 — Biggest possible hidden issue: control group label

This deserves a separate, urgent audit.

The paper seems to define treatment as:

```text
has_young_child = 1 if NCHLT5 > 0
control = NCHLT5 = 0
```

It also repeatedly calls the control group “childless women.”

You must verify whether `NCHLT5 = 0` means “no own children under age five” or “no children at all.” In IPUMS CPS, `NCHLT5` likely counts own children under age five. If so, `NCHLT5 = 0` includes:

- truly childless women;
- mothers whose youngest child is older than five;
- women with older dependent children;
- perhaps women with adult children not in household.

If this is correct, then the paper’s repeated phrase “childless women” is technically wrong. This would be more than cosmetic because the conceptual comparison changes from:

> mothers of young children versus childless women

to:

> women with a young child versus women without a young child

or:

> mothers of children under five versus women without children under five.

This change affects:

- title;
- abstract;
- treatment/control labels;
- interpretation of the motherhood penalty;
- comparison with literature;
- policy implications;
- “narrowing the pre-existing gap” language.

If there is a separate IPUMS variable for number of own children under 18, age of youngest child, number of children ever born, or presence of any own child in household, recommend a cleaner control group or at least a robustness check:

1. Treatment: child under 5.
2. Control A: no own children in household.
3. Control B: youngest child 6–17.
4. Control C: no child under 18.
5. Maybe restrict to women aged 25–50.

This could become the single most important fix if the current label is wrong.

---

# Part 5 — Core empirical questions to answer

Answer these questions in your audit:

## Identification

1. Does the DiD design identify a causal effect of COVID/recovery on mothers with young children, or mainly a descriptive differential trend?
2. Is the parallel trends assumption credible enough?
3. How damaging is the placebo result?
4. Are there secular pre-trends in maternal LFP unrelated to COVID?
5. Are mothers and controls compositionally stable enough over 2018–2024?
6. Does the treatment definition create mechanical compositional changes as children age out?
7. Are state and year-month fixed effects sufficient?
8. Should the paper include state-specific trends?
9. Would age-by-month or age-bin-by-month fixed effects materially improve the design?
10. Does using age as a continuous linear control under-control for life-cycle differences?

## Outcome

1. Is LFP the right primary outcome?
2. Should employment be included as a secondary outcome?
3. Should hours worked be tested if available?
4. Should unemployment be considered separately?
5. Does LFP conflate job-search behaviour and employment in a way that matters for mothers?

## Treatment/control

1. Is “childless women” accurate?
2. Would “women without a young child” be more accurate?
3. Would the core result survive a true childless control group?
4. What happens if the control group is women with older children?
5. What happens if the treatment is child under 3 rather than under 5?
6. What happens if the treatment is child under 6 to align with BLS/public convention?

## Heterogeneity

1. Is married/single the right split, or should it be married/non-married?
2. Are single mothers too heterogeneous internally?
3. Does race/ethnicity matter?
4. Does education explain the married/single split?
5. Does marital status explain the college/non-college split?
6. Are the married-mother gains driven by high-income/college subgroups?
7. Are results different by state childcare environment or school reopening intensity?

## Mechanism

1. Does the paper prove remote work, or only show consistency with remote work?
2. Is college a defensible WFH proxy?
3. Are direct WFH or telework measures available in CPS supplements, ATUS, ACS, O*NET, or other sources?
4. Can the mechanism be tested with triple differences?
5. Are there alternative mechanisms: childcare reopening, wages, household income, sectoral recovery, delayed fertility, changes in marriage composition, or immigration/labour supply shifts?

## External validity and contribution

1. Is the paper U.S.-specific only?
2. Should the paper avoid implying global trends?
3. Is this a contribution to COVID labour literature, motherhood penalty literature, remote work literature, or all three?
4. Which contribution is strongest and easiest to defend?

---

# Part 6 — Prior deep-research synthesis to incorporate carefully

A previous research pass produced the following synthesized assessment. Use it as material to consider, not as final language.

## Topic 1: Has the paper convincingly shown post-pandemic “she-convergence”?

The paper makes a novel and potentially valuable contribution by extending U.S. evidence through December 2024 and showing a modest relative recovery in labour-force participation for mothers of young children versus the control group, especially among married mothers. That headline is consistent with broader post-pandemic labour-market normalisation, but identification is not airtight. The event-study pre-trends appear reassuring, yet the placebo test produces statistically significant fake effects. The best interpretation is therefore:

> The paper provides plausible evidence of a post-pandemic relative maternal recovery, but should frame this as moderate causal evidence rather than definitive proof.

Evidence that supports the paper:

- It uses a large CPS sample over 84 monthly waves.
- The main recovery estimate is positive and statistically significant.
- The event-study visually shows a post-2022 rise.
- The married/single split has a coherent distributional interpretation.
- The fathers falsification does not show symmetric positive gains.
- The college/non-college mechanism test is consistent with the flexibility story.

Evidence that weakens causal certainty:

- The placebo test finds fake acute and fake recovery coefficients.
- Repeated cross-sections cannot show individual re-entry.
- Treatment/control composition shifts over time.
- Fertility changed during COVID.
- The pre-COVID treatment fix only covers a shorter window.
- The control group may be too broad or mislabeled.

Recommended framing:

- Use “evidence consistent with” more often.
- Use “partial and unequal convergence,” not “reversal.”
- Emphasize the inequality point: gains accrue to married/college mothers, not single/non-college mothers.
- Treat policy conclusions as implications conditional on the mechanism, not proof.

## Topic 2: Is remote/hybrid work the mechanism?

Remote/hybrid work is a credible and probably important mechanism, but not fully proven as the dominant cause.

The argument is strongest as triangulation:

1. The paper finds recovery among married and college-educated mothers.
2. Remote work is concentrated among educated/professional workers.
3. Recent external work finds WFH feasibility reduces motherhood employment penalties.
4. Single and non-college mothers do not benefit, matching unequal access to flexibility.

But the paper’s internal mechanism test is indirect:

- Occupation is observed only for employed women.
- NILF women are central to the LFP outcome but lack current occupation.
- Education is a proxy for WFH feasibility, not WFH itself.
- The paper cannot directly observe employer remote-work policy or actual days worked from home.

Recommended framing:

- Say “consistent with a remote/flexible work channel.”
- Avoid “remote work drove the recovery” unless stronger tests are added.
- Consider broadening mechanism from “WFH” to “schedule flexibility and reduced fixed costs of work.”
- Consider alternative channels and explain why they are less likely, without saying they are ruled out.

---

# Part 7 — External benchmark facts to verify and use only if appropriate

Verify all external facts before using them in final recommendations. The following were identified as potentially useful:

1. **BLS Employment Characteristics of Families 2025**
   - Official BLS release.
   - Mothers with children under age 6 had 68.0% labour-force participation in 2025.
   - Mothers whose youngest child was 6–17 had 78.2% participation.
   - Married mothers had 72.1% participation; mothers with other marital statuses had 78.1%.
   - Interpretation: the motherhood/young-child participation gap remained substantial in 2025, so the paper should frame convergence as partial.
   - URL: https://www.bls.gov/news.release/famee.nr0.htm

2. **BLS American Time Use Survey 2025**
   - Official BLS release.
   - Working from home remained common after the pandemic.
   - Prior research pass found: 35% of employed people did some or all work at home on days worked; employed women more than men; bachelor’s+ much more than high-school-only.
   - Interpretation: supports the idea that WFH is structurally relevant and unequally distributed.
   - URL: https://www.bls.gov/news.release/atus.nr0.htm

3. **Harrington and Kahn 2025 NBER Working Paper 34147**
   - Finds that higher WFH feasibility narrows the motherhood employment gap.
   - Prior research pass found: a 10 percentage point increase in WFH feasibility raises mothers’ employment by 0.78 pp relative to other women.
   - Interpretation: strong external mechanism support.
   - URL: https://www.nber.org/papers/w34147

4. **Di Filippo, Escobar, and Facal 2025 arXiv paper**
   - Studies remote work and women’s labour supply via husbands’ WFH exposure.
   - Prior research pass found: women whose husbands experienced larger WFH increases are over 2 pp more likely to be employed, with evidence of childcare reallocation.
   - Interpretation: useful but should be treated as newer/preprint evidence.
   - URL: https://arxiv.org/abs/2508.08184

Do not overload the paper with these unless they help a precise point.

---

# Part 8 — Diagrams and conceptual visuals to consider

The previous research pass included a conceptual diagram. Consider whether the paper would benefit from a clearer mechanism figure, either in the main text or appendix.

Potential diagram:

```mermaid
flowchart LR
    A[COVID shock] --> B[School and childcare closures]
    A --> C[Sector shutdowns]
    B --> D[Higher maternal care burden]
    C --> E[Large gender-level job losses]

    F[Remote and hybrid work normalises after 2021] --> G[Lower fixed cost of combining work and care]
    G --> H[Relative gains for mothers in remote-capable jobs]

    I[Low-WFH occupations] --> J[Little flexibility dividend]
    K[Single-parent constraints] --> J
```

Use this only if it clarifies rather than adds fluff. If included, adapt it to an economics-paper style. A clean conceptual figure could help distinguish:

- acute gender-level sector shock;
- within-female childcare shock;
- post-2021 flexibility mechanism;
- unequal access by marital status, education, and occupation.

---

# Part 9 — Possible revised argument structure

Consider whether the paper should be reorganized around a cleaner thesis:

## Possible revised thesis

> The pandemic did not produce a persistent within-female labour-force participation penalty for mothers of young children relative to women without young children. Instead, from 2022 onward, mothers experienced a modest relative recovery. This recovery was concentrated among married and college-educated mothers, consistent with unequal access to remote-compatible and flexible work. The result is best interpreted as a partial, unequal convergence rather than a broad reversal of the motherhood penalty.

## Possible revised contribution statement

> This paper contributes to the COVID labour-market literature by extending the mother-versus-non-young-child comparison through 2024 and showing that the post-pandemic recovery phase differs from the acute she-cession phase. It contributes to the motherhood-penalty literature by documenting that flexibility-related gains were concentrated among advantaged mothers, leaving single and non-college mothers behind.

## Possible revised limitation statement

> Because the CPS is a repeated cross-section and the young-child treatment status changes mechanically with fertility and child aging, the estimates should be interpreted as group-level differential trends rather than direct individual re-entry effects. The mechanism evidence is consistent with remote/flexible work but remains indirect because remote-work access is proxied rather than observed for all women.

---

# Part 10 — Concrete additional tests to recommend or run if possible

If code and data are available, assess feasibility and prioritize.

## Highest priority tests

1. **Fix/clarify control group.** Determine whether control means truly childless or no child under five. This is priority zero.

2. **Age-restricted robustness.** Re-run main phase DiD for women aged 25–50 or 25–54. This directly addresses heterogeneous control composition.

3. **Alternative control groups.** If variables allow:
   - no own children in household;
   - youngest child 6–17;
   - no children under 18;
   - older-child mothers.

4. **Alternative treatment age thresholds.** Test child under 3, under 5, under 6.

5. **Formal pre-trend test.** Add joint test of event-study leads.

6. **Multiple placebo cutoffs.** Not just April 2018. Test a range of fake shocks in pre-COVID years.

7. **Employment outcome.** Re-run with employment, not only LFP.

8. **Age-bin-by-month fixed effects.** If feasible, control flexibly for life-cycle shocks by including age-bin × date fixed effects or age group × date fixed effects.

9. **Education × date fixed effects.** Since education strongly relates to WFH and LFP trends, consider whether education group time trends absorb the recovery. This is demanding but informative.

10. **Triple-difference mechanism.** Mother × recovery × college, or mother × recovery × WFH proxy, with all lower-order interactions. Interpret carefully.

## Medium priority tests

11. Race/ethnicity heterogeneity.
12. State childcare cost or school reopening interaction.
13. Industry controls in employed-only sample.
14. Occupation-level WFH test in employed-only sample.
15. Exclude healthcare/education or frontline sectors to test sector-composition explanation.
16. Married mothers with/without spouse employed if data allow.
17. Number of young children if available.
18. Event-study separately for married, non-married, college, non-college.
19. Robustness excluding 2020 to focus on recovery.
20. Wild cluster bootstrap p-values for key estimates.

## Lower priority / only if time allows

21. Cross-country extension.
22. Full panel CPS linking.
23. SIPP replication.
24. ATUS mechanism replication.
25. ACS comparison.

---

# Part 11 — Writing and rhetoric audit

Search for overclaiming language. Make a table with:

| Current wording | Problem | Safer wording |
|---|---|---|

Likely words/phrases to inspect:

- “driven by”
- “caused by”
- “proves”
- “ruled out”
- “must reflect”
- “entirely concentrated”
- “first systematic measurement”
- “no existing paper”
- “the answer is”
- “directly evidenced”
- “tracks WFH feasibility directly”
- “the recovery confirms Goldin”
- “cannot be explained by”
- “the most credible finding”

Preferred safer language:

- “consistent with”
- “suggests”
- “points toward”
- “is difficult to reconcile with”
- “does not support”
- “provides suggestive evidence”
- “partial and unequal convergence”
- “group-level recovery”
- “the timing and heterogeneity align with”

Do not make the paper timid. Make it defensible.

---

# Part 12 — Potential revised sections to draft

After the audit, draft improved text for the sections where revision would have the highest payoff. Do not rewrite the entire paper unless asked. Provide modular paste-ready blocks.

Possible blocks:

1. Revised abstract.
2. Revised final paragraph of introduction.
3. Revised contribution paragraph.
4. Revised identification/parallel trends paragraph.
5. Revised placebo-test discussion.
6. Revised mechanism paragraph.
7. Revised limitations paragraph.
8. Revised conclusion.

The revised abstract should probably include:

- The data and design.
- The main recovery estimate.
- The married/single or college/non-college inequality.
- The mechanism as “consistent with remote/flexible work,” not proven.
- The identification caveat in subtle form.

Example style target:

> Using monthly CPS data from 2018–2024, we compare labour-force participation among women with a child under five to women without a young child across the acute COVID shock, reopening, and recovery. We find little evidence of a persistent within-female maternal penalty during the acute phase. Instead, by 2022–2024, women with young children gained modestly relative to the comparison group. This convergence was concentrated among married and college-educated mothers, while non-married and non-college mothers saw little improvement. The timing and subgroup pattern are consistent with a post-pandemic flexibility channel, but the estimates should be interpreted as group-level differential trends rather than direct individual re-entry effects.

Adapt based on your actual audit findings.

---

# Part 13 — Final deliverables expected from you

Produce the following files in `fable5_audit/`:

## 1. `00_project_map.md`

- List files inspected.
- Explain what each file appears to do.
- Identify latest paper/source/code.
- Note missing files needed for full replication.

## 2. `01_executive_audit.md`

A concise but substantive audit with:

- Overall judgement.
- Strongest contributions.
- Biggest risks.
- Whether the main claim is credible.
- Whether the mechanism is credible.
- What must be changed before submission.

## 3. `02_empirical_red_flags.md`

A deeper empirical audit with sections:

- Treatment/control definition.
- Parallel trends.
- Placebo issue.
- Fertility/composition.
- Repeated cross-section limitation.
- WFH mechanism.
- Robustness priorities.

## 4. `03_high_value_revision_plan.md`

A ranked action plan:

- Tier 1: must do.
- Tier 2: should do.
- Tier 3: nice to have.
- For each task: expected benefit, difficulty, files/code involved, and suggested exact implementation.

## 5. `04_rewrite_suggestions.md`

Paste-ready improved text for key sections.

## 6. `05_prompt_for_next_agent.md`

A shorter follow-up prompt that can be given to another agent or to yourself for the next concrete implementation round. It should be specific and operational, not broad.

Optional if code/data allow:

## 7. `06_replication_check.md`

- Table comparing paper numbers to reproduced numbers.
- Any mismatches.
- Code paths used.

## 8. `07_new_tests_plan_or_results.md`

- If you can run tests, report results.
- If not, provide exact code-level plan.

---

# Part 14 — Suggested final response format

At the end of your run, provide a short summary to the user in this format:

```markdown
## Bottom line
[3–5 sentences]

## Biggest finding from the audit
[The most important thing discovered, especially if control group label or placebo issue is serious.]

## What I created
- fable5_audit/00_project_map.md
- fable5_audit/01_executive_audit.md
- ...

## Highest-value next move
[One concrete recommendation.]

## Caveats
[What you could not verify because files/data/code were missing.]
```

---

# Part 15 — Do not miss these core questions

Before finishing, explicitly answer:

1. Is the paper’s central claim basically right, overstated, or unsupported?
2. Is the control group actually childless women, or just women without children under five?
3. How serious is the placebo problem?
4. What one additional robustness check would most improve credibility?
5. What one wording change would most reduce overclaiming?
6. What is the best version of the paper’s contribution?
7. Should the paper lean more into “COVID she-cession revision,” “remote work and motherhood penalty,” or “unequal flexibility dividend”?
8. What should be done next if there are only 2 hours?
9. What should be done next if there is one full day?
10. What should be done next if there is one week?

---

# Final instruction

Be independent. The previous feedback is useful but not authoritative. The best output is not a longer version of this prompt; it is a precise, file-grounded plan for making the paper stronger, more credible, and harder to criticize.
