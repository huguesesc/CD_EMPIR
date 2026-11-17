# ================================================================
# FROM SHE-CESSION TO SHE-CONVERGENCE
# COVID-19 and the Gender Labour Force Participation Gap, 2018-2024
# Hugues Esclapez, Milan Goossens, Noussaiba Hamimid
# ================================================================
# LANGUAGE: R
# DATA:     /Users/huguesesclapez/Desktop/data_empir/cps_00012.csv.gz
# OUTPUT:   /Users/huguesesclapez/Desktop/empirical_project/output/
# ================================================================

library(data.table)   # fast data wrangling
library(fixest)       # high-dimensional FE regressions + clustering
library(ggplot2)      # figures
library(modelsummary) # regression tables → LaTeX / Word

# ── 0. PATHS ─────────────────────────────────────────────────────────────────

library(here)
DATA_PATH   <- here("data_empir", "cps_00012.csv.gz")
OUT_DIR     <- here("empirical_project", "output")
FIG_DIR     <- file.path(OUT_DIR, "figures")
TAB_DIR     <- file.path(OUT_DIR, "tables")

dir.create(FIG_DIR, recursive = TRUE, showWarnings = FALSE)
dir.create(TAB_DIR, recursive = TRUE, showWarnings = FALSE)

# ── 1. LOAD RAW DATA ─────────────────────────────────────────────────────────

cat("Loading data...\n")
raw <- fread(DATA_PATH)
cat("Rows loaded:", nrow(raw), "\n")

# ── 2. VARIABLE CONSTRUCTION ─────────────────────────────────────────────────

cat("Constructing variables...\n")

dt <- copy(raw)

# --- 2a. Outcome: Labour Force Participation ---------------------------------
# WKSTAT codes:
#   11-42  = employed (various arrangements)
#   50, 60 = unemployed seeking work
#   99     = NILF (not in labour force)
dt[, lfp := as.integer(WKSTAT %in% c(11:42, 50, 60))]

# --- 2b. Sample: women aged 18-64 -------------------------------------------
# SEX == 2 → female in IPUMS CPS
dt <- dt[SEX == 2 & AGE >= 18 & AGE <= 64]
cat("Sample after restriction (women 18-64):", nrow(dt), "\n")

# --- 2c. Treatment: has young child (NCHLT5 > 0) ----------------------------
dt[, has_young_child := as.integer(NCHLT5 > 0)]

# --- 2d. Year-month date variable -------------------------------------------
dt[, date := YEAR * 100L + MONTH]

# --- 2e. Phase dummies -------------------------------------------------------
# Pre-COVID  : Jan 2018 – Mar 2020   (reference, absorbed by date FEs)
# Acute      : Apr 2020 – Dec 2020
# Reopen     : Jan 2021 – Dec 2021
# Recovery   : Jan 2022 – Dec 2024

dt[, acute    := as.integer(date >= 202004L & date <= 202012L)]
dt[, reopen   := as.integer(date >= 202101L & date <= 202112L)]
dt[, recovery := as.integer(date >= 202201L & date <= 202412L)]
dt[, post     := as.integer(date >= 202004L)]   # for simple DiD

# --- 2f. Marital status (for heterogeneity) ---------------------------------
# MARST == 1 → married, spouse present
# MARST %in% 3:6 → widowed / divorced / separated / never married
dt[, married := as.integer(MARST == 1)]

# --- 2g. Education as factor (for FEs via fixest i()) -----------------------
dt[, educ_f := factor(EDUC)]

# --- 2h. State as factor for clustering -------------------------------------
dt[, statefip_f := factor(STATEFIP)]

# ── 3. SUMMARY STATISTICS ────────────────────────────────────────────────────

cat("Building summary statistics...\n")

# Split by group × period
sumstat <- function(data, label) {
  pre  <- data[date < 202004L]
  post <- data[date >= 202004L]
  data.frame(
    Group        = label,
    N_pre        = nrow(pre),
    N_post       = nrow(post),
    LFP_pre      = weighted.mean(pre$lfp,  pre$WTFINL,  na.rm = TRUE),
    LFP_post     = weighted.mean(post$lfp, post$WTFINL, na.rm = TRUE),
    Age_mean     = weighted.mean(data$AGE, data$WTFINL, na.rm = TRUE),
    Share_married = weighted.mean(data$married, data$WTFINL, na.rm = TRUE)
  )
}

tab_stats <- rbind(
  sumstat(dt,                            "All women 18-64"),
  sumstat(dt[has_young_child == 1],      "Mothers (child < 5)"),
  sumstat(dt[has_young_child == 0],      "Childless women"),
  sumstat(dt[has_young_child == 1 & married == 1], "Married mothers"),
  sumstat(dt[has_young_child == 1 & married == 0], "Single mothers")
)

tab_stats[, 4:7] <- round(tab_stats[, 4:7], 4)
write.csv(tab_stats, file.path(TAB_DIR, "summary_stats.csv"), row.names = FALSE)
cat("Summary stats written.\n")
print(tab_stats)

# ── 4. REGRESSIONS ───────────────────────────────────────────────────────────
# All models: LPM, weights = WTFINL, SEs clustered at state level

cat("Running regressions...\n")

# --- Model 1: Simple DiD (single post-period coefficient) -------------------
m1 <- feols(
  lfp ~ has_young_child * post + AGE + i(educ_f) | statefip_f + date,
  data    = dt,
  weights = ~WTFINL,
  cluster = ~statefip_f
)

# --- Model 2: Phase DiD (main result) ----------------------------------------
m2 <- feols(
  lfp ~ has_young_child * (acute + reopen + recovery) + AGE + i(educ_f) | statefip_f + date,
  data    = dt,
  weights = ~WTFINL,
  cluster = ~statefip_f
)

# --- Model 3a: Heterogeneity — married mothers vs childless married ----------
m3_married <- feols(
  lfp ~ has_young_child * (acute + reopen + recovery) + AGE + i(educ_f) | statefip_f + date,
  data    = dt[married == 1],
  weights = ~WTFINL,
  cluster = ~statefip_f
)

# --- Model 3b: Heterogeneity — single mothers vs childless single ------------
m3_single <- feols(
  lfp ~ has_young_child * (acute + reopen + recovery) + AGE + i(educ_f) | statefip_f + date,
  data    = dt[married == 0],
  weights = ~WTFINL,
  cluster = ~statefip_f
)

cat("Models 1-3 done.\n")
etable(m1, m2, m3_married, m3_single, cluster = ~statefip_f)

# ── 5. REGRESSION TABLE ───────────────────────────────────────────────────────

coef_map <- c(
  "has_young_child"          = "Mothers (= 1 if child < 5)",
  "has_young_child:post"     = "Mothers × Post-COVID",
  "has_young_child:acute"    = "Mothers × Acute (Apr–Dec 2020)",
  "has_young_child:reopen"   = "Mothers × Reopen (2021)",
  "has_young_child:recovery" = "Mothers × Recovery (2022–2024)",
  "AGE"                      = "Age"
)

gof_map <- list(
  list("raw" = "nobs",         "clean" = "N",           "fmt" = 0),
  list("raw" = "r.squared",    "clean" = "R²",           "fmt" = 3),
  list("raw" = "FE: statefip_f", "clean" = "State FE",  "fmt" = 0),
  list("raw" = "FE: date",     "clean" = "Date FE",      "fmt" = 0)
)

models_main <- list(
  "Simple DiD" = m1,
  "Phase DiD"  = m2,
  "Married"    = m3_married,
  "Single"     = m3_single
)

modelsummary(
  models_main,
  coef_map = coef_map,
  gof_map  = gof_map,
  stars    = c("*" = .1, "**" = .05, "***" = .01),
  title    = "LFP DiD Estimates: Mothers vs Childless Women",
  notes    = "LPM with state and year-month FEs. SEs clustered by state. Weights: WTFINL.",
  output   = file.path(TAB_DIR, "main_regression_table.tex")
)

modelsummary(
  models_main,
  coef_map = coef_map,
  gof_map  = gof_map,
  stars    = c("*" = .1, "**" = .05, "***" = .01),
  title    = "LFP DiD Estimates: Mothers vs Childless Women",
  notes    = "LPM with state and year-month FEs. SEs clustered by state. Weights: WTFINL.",
  output   = file.path(TAB_DIR, "main_regression_table.html")
)

cat("Regression tables written.\n")

# ── 6. FIGURE 1: RAW LFP TRENDS ──────────────────────────────────────────────

cat("Building Figure 1 — raw LFP trends...\n")

monthly_lfp <- dt[, .(
  lfp_w = weighted.mean(lfp, WTFINL, na.rm = TRUE)
), by = .(date, has_young_child)]

monthly_lfp[, group := ifelse(has_young_child == 1, "Mothers (child < 5)", "Childless women")]
monthly_lfp[, year_month := as.Date(
  paste0(substr(date, 1, 4), "-", substr(date, 5, 6), "-01")
)]

fig1 <- ggplot(monthly_lfp, aes(x = year_month, y = lfp_w, colour = group)) +
  geom_line(linewidth = 0.8) +
  geom_vline(xintercept = as.Date("2020-04-01"), linetype = "dashed", colour = "grey30") +
  annotate("text", x = as.Date("2020-05-01"), y = 0.92,
           label = "COVID onset\n(Apr 2020)", hjust = 0, size = 3, colour = "grey30") +
  scale_y_continuous(labels = scales::percent_format(accuracy = 1),
                     limits = c(0.55, 0.95)) +
  scale_colour_manual(values = c("Mothers (child < 5)" = "#E07B54",
                                 "Childless women"     = "#4C72B0")) +
  labs(
    title    = "Labour Force Participation: Mothers vs Childless Women",
    subtitle = "Women aged 18–64, IPUMS CPS 2018–2024",
    x        = NULL, y = "LFP rate", colour = NULL
  ) +
  theme_bw(base_size = 12) +
  theme(legend.position = "bottom")

ggsave(file.path(FIG_DIR, "fig1_lfp_trends.pdf"), fig1, width = 8, height = 5)
ggsave(file.path(FIG_DIR, "fig1_lfp_trends.png"), fig1, width = 8, height = 5, dpi = 300)
cat("Figure 1 saved.\n")

# ── 7. FIGURE 2: EVENT STUDY ──────────────────────────────────────────────────
# Run month-by-month DiD: has_young_child × i(date) relative to Mar 2020
# Omit the last pre-period month (Mar 2020 = 202003) as reference

cat("Building Figure 2 — event study...\n")

# Create relative time (months since Apr 2020 = 0; Mar 2020 = -1 = reference)
dt[, rel_time := (YEAR - 2020L) * 12L + (MONTH - 4L)]
# rel_time = 0  → Apr 2020 (first treated month)
# rel_time = -1 → Mar 2020 (reference month, omitted)

# Only keep obs from Jan 2018 (rel_time = -27) to Dec 2024 (rel_time = 56)
# Reference: rel_time == -1 (absorbed automatically by omitting)

es <- feols(
  lfp ~ has_young_child + i(rel_time, has_young_child, ref = -1) + AGE + i(educ_f) | statefip_f + date,
  data    = dt,
  weights = ~WTFINL,
  cluster = ~statefip_f
)

# Extract coefficients for interaction terms
es_coefs <- as.data.table(coeftable(es), keep.rownames = "term")
es_coefs <- es_coefs[grepl("rel_time::", term)]
es_coefs[, rel_time := as.integer(gsub(".*rel_time::(-?[0-9]+):.*", "\\1", term))]
setnames(es_coefs, c("Estimate", "Std. Error"), c("coef", "se"))
es_coefs[, ci_lo := coef - 1.96 * se]
es_coefs[, ci_hi := coef + 1.96 * se]

# Add the reference period (coef = 0 by construction)
ref_row <- data.table(term = "ref", coef = 0, se = 0, ci_lo = 0, ci_hi = 0, rel_time = -1L)
es_plot <- rbind(es_coefs[, .(rel_time, coef, se, ci_lo, ci_hi)], ref_row[, .(rel_time, coef, se, ci_lo, ci_hi)])
setorder(es_plot, rel_time)

fig2 <- ggplot(es_plot, aes(x = rel_time, y = coef)) +
  geom_hline(yintercept = 0, colour = "grey50") +
  geom_vline(xintercept = -0.5, linetype = "dashed", colour = "grey30") +
  geom_ribbon(aes(ymin = ci_lo, ymax = ci_hi), alpha = 0.2, fill = "#4C72B0") +
  geom_line(colour = "#4C72B0", linewidth = 0.8) +
  geom_point(colour = "#4C72B0", size = 1.5) +
  annotate("text", x = -0.5, y = max(es_plot$ci_hi, na.rm = TRUE) * 0.9,
           label = "COVID onset", hjust = 1.1, size = 3, colour = "grey30") +
  labs(
    title    = "Event Study: Monthly DiD Coefficients",
    subtitle = "Effect on LFP: Mothers vs Childless Women (ref = Mar 2020)\n95% CI, SEs clustered by state",
    x        = "Months relative to Apr 2020",
    y        = "β (LFP gap relative to reference)"
  ) +
  theme_bw(base_size = 12)

ggsave(file.path(FIG_DIR, "fig2_event_study.pdf"), fig2, width = 9, height = 5)
ggsave(file.path(FIG_DIR, "fig2_event_study.png"), fig2, width = 9, height = 5, dpi = 300)
cat("Figure 2 saved.\n")

# ── 8. ROBUSTNESS ─────────────────────────────────────────────────────────────

cat("Running robustness checks...\n")

# --- R1: Narrow window 2019-2022 --------------------------------------------
dt_narrow <- dt[YEAR >= 2019 & YEAR <= 2022]

r1 <- feols(
  lfp ~ has_young_child * (acute + reopen + recovery) + AGE + i(educ_f) | statefip_f + date,
  data    = dt_narrow,
  weights = ~WTFINL,
  cluster = ~statefip_f
)

# --- R2: Married mothers separately -----------------------------------------
r2_married <- feols(
  lfp ~ has_young_child * (acute + reopen + recovery) + AGE + i(educ_f) | statefip_f + date,
  data    = dt[married == 1],
  weights = ~WTFINL,
  cluster = ~statefip_f
)

# --- R3: Single mothers separately ------------------------------------------
r3_single <- feols(
  lfp ~ has_young_child * (acute + reopen + recovery) + AGE + i(educ_f) | statefip_f + date,
  data    = dt[married == 0],
  weights = ~WTFINL,
  cluster = ~statefip_f
)

cat("Robustness regressions done.\n")
etable(r1, r2_married, r3_single, cluster = ~statefip_f)

models_robust <- list(
  "Narrow window (2019-2022)" = r1,
  "Married women"             = r2_married,
  "Single women"              = r3_single
)

modelsummary(
  models_robust,
  coef_map = coef_map,
  gof_map  = gof_map,
  stars    = c("*" = .1, "**" = .05, "***" = .01),
  title    = "Robustness Checks",
  notes    = "LPM with state and year-month FEs. SEs clustered by state. Weights: WTFINL.",
  output   = file.path(TAB_DIR, "robustness_table.tex")
)

modelsummary(
  models_robust,
  coef_map = coef_map,
  gof_map  = gof_map,
  stars    = c("*" = .1, "**" = .05, "***" = .01),
  title    = "Robustness Checks",
  notes    = "LPM with state and year-month FEs. SEs clustered by state. Weights: WTFINL.",
  output   = file.path(TAB_DIR, "robustness_table.html")
)

cat("Robustness tables written.\n")

# ── 9. ROBUSTNESS: PRE-COVID TREATMENT (FERTILITY ENDOGENEITY) ────────────────
# Professor concern: NCHLT5 is dynamic — COVID baby bust/boom changes treatment
# group composition non-randomly. Women who chose to have children in 2021-2023
# may be positively selected (stable, remote-compatible), upward-biasing recovery.
# Fix: define treatment based on pre-COVID births using YNGCH (age of youngest child).
# Birth year of youngest child ≈ YEAR - YNGCH. YNGCH == 99 → no children.

cat("Running pre-COVID treatment robustness (fertility endogeneity fix)...\n")

dt[, birth_yr_youngest := fifelse(YNGCH < 90, YEAR - YNGCH, NA_integer_)]
dt[, pre_covid_child   := as.integer(!is.na(birth_yr_youngest) & birth_yr_youngest < 2020)]

# Restrict to 2018–2022: pre-COVID children (born ≤2019) age out of under-5
# by 2024, so later years have essentially no pre-COVID young children.
dt_precovid <- dt[YEAR <= 2022]

r_precovid <- feols(
  lfp ~ pre_covid_child * (acute + reopen + recovery) + AGE + i(educ_f) | statefip_f + date,
  data    = dt_precovid,
  weights = ~WTFINL,
  cluster = ~statefip_f
)

cat("Pre-COVID treatment robustness:\n")
etable(r_precovid)

# ── 10. FATHERS DiD (MECHANISM + FALSIFICATION) ───────────────────────────────
# If the recovery is driven by remote work/childcare normalisation (a household-
# level shock), fathers of young children should also show positive effects —
# but weaker than mothers (childcare burden falls more on women). A zero effect
# for fathers would support a mother-specific, childcare-burden story.

cat("Running fathers DiD...\n")

dt_men <- copy(raw[SEX == 1 & AGE >= 18 & AGE <= 64])
dt_men[, lfp            := as.integer(WKSTAT %in% c(11:42, 50, 60))]
dt_men[, has_young_child := as.integer(NCHLT5 > 0)]
dt_men[, date           := YEAR * 100L + MONTH]
dt_men[, acute          := as.integer(date >= 202004L & date <= 202012L)]
dt_men[, reopen         := as.integer(date >= 202101L & date <= 202112L)]
dt_men[, recovery       := as.integer(date >= 202201L & date <= 202412L)]
dt_men[, educ_f         := factor(EDUC)]
dt_men[, statefip_f     := factor(STATEFIP)]

m_fathers <- feols(
  lfp ~ has_young_child * (acute + reopen + recovery) + AGE + i(educ_f) | statefip_f + date,
  data    = dt_men,
  weights = ~WTFINL,
  cluster = ~statefip_f
)

cat("Fathers DiD:\n")
etable(m_fathers)

# ── 11. COMPOSITION CHECK: SHARE OF MOTHERS OVER TIME ─────────────────────────
# Visual test for fertility endogeneity. If COVID baby bust (2020-2021) and baby
# boom (2022-2023) are visible in the share of women with NCHLT5 > 0, it confirms
# the treatment group composition shifts non-randomly — motivating the fix above.

cat("Building Figure 3 — composition check...\n")

composition <- dt[, .(
  share_mothers = weighted.mean(has_young_child, WTFINL, na.rm = TRUE)
), by = date]
composition[, year_month := as.Date(paste0(substr(date,1,4),"-",substr(date,5,6),"-01"))]

fig_comp <- ggplot(composition, aes(x = year_month, y = share_mothers)) +
  geom_line(colour = "#E07B54", linewidth = 0.8) +
  geom_vline(xintercept = as.Date("2020-04-01"), linetype = "dashed", colour = "grey30") +
  annotate("text", x = as.Date("2020-06-01"),
           y = min(composition$share_mothers) + diff(range(composition$share_mothers)) * 0.85,
           label = "COVID onset", hjust = 0, size = 3, colour = "grey30") +
  scale_y_continuous(labels = scales::percent_format(accuracy = 0.1)) +
  labs(
    title    = "Share of Women with a Child Under 5 Over Time",
    subtitle = "Women aged 18–64, IPUMS CPS 2018–2024\nFlat = no composition change; dip/spike = evidence of fertility endogeneity",
    x = NULL, y = "Share with NCHLT5 > 0"
  ) +
  theme_bw(base_size = 12)

ggsave(file.path(FIG_DIR, "fig3_composition_check.pdf"), fig_comp, width = 8, height = 5)
ggsave(file.path(FIG_DIR, "fig3_composition_check.png"), fig_comp, width = 8, height = 5, dpi = 300)
cat("Figure 3 (composition check) saved.\n")

# ── 12. PLACEBO TEST: FAKE COVID IN APRIL 2018 ────────────────────────────────
# Assign a fake shock in April 2018, restrict to 2016–2019 (entirely pre-COVID).
# Finding no significant interactions validates that our results are not driven
# by pre-existing differential trends between mothers and childless women.

cat("Running placebo test (fake COVID = Apr 2018)...\n")

dt_placebo <- dt[YEAR >= 2016 & YEAR <= 2019]
dt_placebo[, acute_fake    := as.integer(date >= 201804L & date <= 201812L)]
dt_placebo[, recovery_fake := as.integer(date >= 201901L)]

m_placebo <- feols(
  lfp ~ has_young_child * (acute_fake + recovery_fake) + AGE + i(educ_f) | statefip_f + date,
  data    = dt_placebo,
  weights = ~WTFINL,
  cluster = ~statefip_f
)

cat("Placebo test (fake COVID = Apr 2018):\n")
etable(m_placebo)

# ── 13. MECHANISM: TELEWORK HOURS (BONUS — TELWRKHR AVAILABLE IN DATA) ────────
# TELWRKHR records hours worked from home. If the recovery is driven by remote
# work normalisation, mothers of young children in 2022-2024 should show
# HIGHER telework hours relative to childless women than in the pre-COVID period.
# This is a direct test of the mechanism — rare to have in a paper like this.

cat("Running telework mechanism test...\n")

# TELWRKHR: 0 = no telework, 997/999 = NIU/missing — recode to NA
dt[, telework := fifelse(TELWRKHR %in% c(997L, 999L), NA_real_, as.numeric(TELWRKHR))]

# Restrict to employed women only (telework only meaningful if employed)
dt_emp <- dt[lfp == 1 & !is.na(telework)]

m_telework <- feols(
  telework ~ has_young_child * (acute + reopen + recovery) + AGE + i(educ_f) | statefip_f + date,
  data    = dt_emp,
  weights = ~WTFINL,
  cluster = ~statefip_f
)

cat("Telework mechanism test:\n")
etable(m_telework)

# ── 14. COMBINED ENDOGENEITY/ROBUSTNESS TABLE ─────────────────────────────────

coef_map2 <- c(
  "pre_covid_child"              = "Pre-COVID mothers (= 1 if child born < 2020)",
  "pre_covid_child:acute"        = "Pre-COVID mothers × Acute",
  "pre_covid_child:reopen"       = "Pre-COVID mothers × Reopen",
  "pre_covid_child:recovery"     = "Pre-COVID mothers × Recovery",
  "has_young_child:acute_fake"   = "Mothers × Acute (PLACEBO)",
  "has_young_child:recovery_fake"= "Mothers × Recovery (PLACEBO)",
  "has_young_child:acute"        = "Fathers with child × Acute",
  "has_young_child:reopen"       = "Fathers with child × Reopen",
  "has_young_child:recovery"     = "Fathers with child × Recovery",
  "AGE"                          = "Age"
)

models_endogeneity <- list(
  "Pre-COVID treatment\n(2018–2022)" = r_precovid,
  "Placebo\n(fake COVID 2018)"       = m_placebo,
  "Fathers DiD"                      = m_fathers
)

modelsummary(
  models_endogeneity,
  coef_map = coef_map2,
  stars    = c("*" = .1, "**" = .05, "***" = .01),
  title    = "Endogeneity Checks: Pre-COVID Treatment, Placebo, and Fathers",
  notes    = "LPM with state and year-month FEs. SEs clustered by state. Weights: WTFINL. Pre-COVID treatment restricted to 2018-2022.",
  output   = file.path(TAB_DIR, "endogeneity_table.tex")
)

modelsummary(
  models_endogeneity,
  coef_map = coef_map2,
  stars    = c("*" = .1, "**" = .05, "***" = .01),
  title    = "Endogeneity Checks: Pre-COVID Treatment, Placebo, and Fathers",
  notes    = "LPM with state and year-month FEs. SEs clustered by state. Weights: WTFINL. Pre-COVID treatment restricted to 2018-2022.",
  output   = file.path(TAB_DIR, "endogeneity_table.html")
)

cat("Endogeneity table written.\n")

# ── 15. DONE ───────────────────────────────────────────────────────────────────

cat("\n=== ALL DONE ===\n")
cat("Figures :", list.files(FIG_DIR), "\n")
cat("Tables  :", list.files(TAB_DIR), "\n")
