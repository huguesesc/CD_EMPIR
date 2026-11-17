# ================================================================
# ENDOGENEITY CHECKS — Professor Feedback
# Sections 9-14 from analysis.R, run standalone
# ================================================================

library(data.table)
library(fixest)
library(ggplot2)
library(modelsummary)

library(here)
DATA_PATH <- here("data_empir", "cps_00012.csv.gz")
OUT_DIR   <- here("empirical_project", "output")
FIG_DIR   <- file.path(OUT_DIR, "figures")
TAB_DIR   <- file.path(OUT_DIR, "tables")

# ── LOAD + CONSTRUCT (same as analysis.R) ────────────────────────────────────

cat("Loading data...\n")
# Select only needed columns; exclude TELWRKHR (2020+ variable, causes type warnings)
COLS <- c("YEAR","MONTH","STATEFIP","WTFINL","AGE","SEX","MARST",
          "NCHLT5","NCHILD","YNGCH","WKSTAT","EDUC")
raw <- fread(DATA_PATH, select = COLS)
cat("Rows loaded:", nrow(raw), "\n")

dt <- copy(raw[SEX == 2 & AGE >= 18 & AGE <= 64])
cat("Women 18-64:", nrow(dt), "\n")

dt[, lfp            := as.integer(WKSTAT %in% c(11:42, 50, 60))]
dt[, has_young_child := as.integer(NCHLT5 > 0)]
dt[, date           := YEAR * 100L + MONTH]
dt[, acute          := as.integer(date >= 202004L & date <= 202012L)]
dt[, reopen         := as.integer(date >= 202101L & date <= 202112L)]
dt[, recovery       := as.integer(date >= 202201L & date <= 202412L)]
dt[, married        := as.integer(MARST == 1)]
dt[, educ_f         := factor(EDUC)]
dt[, statefip_f     := factor(STATEFIP)]

# ── 9. PRE-COVID TREATMENT (FERTILITY ENDOGENEITY FIX) ───────────────────────
# YNGCH = age of youngest own child. YNGCH == 99 means no children.
# Birth year of youngest child ≈ YEAR - YNGCH.
# Pre-COVID child = born before April 2020 (birth year < 2020).

cat("\n--- Section 9: Pre-COVID treatment robustness ---\n")

dt[, birth_yr_youngest := fifelse(YNGCH < 90, YEAR - YNGCH, NA_integer_)]
dt[, pre_covid_child   := as.integer(!is.na(birth_yr_youngest) & birth_yr_youngest < 2020)]

# How many pre-COVID mothers per year? (sanity check)
cat("Pre-COVID mothers by year:\n")
print(dt[, .(n_precovid = sum(pre_covid_child), pct = mean(pre_covid_child)), by = YEAR][order(YEAR)])

# Restrict to 2018-2022: pre-COVID children (born ≤2019) age out by 2024
dt_precovid <- dt[YEAR <= 2022]

r_precovid <- feols(
  lfp ~ pre_covid_child * (acute + reopen + recovery) + AGE + i(educ_f) | statefip_f + date,
  data    = dt_precovid,
  weights = ~WTFINL,
  cluster = ~statefip_f
)

cat("\nPre-COVID treatment robustness:\n")
etable(r_precovid,
       keep = "pre_covid_child",
       signif.code = c("***"=.01,"**"=.05,"*"=.1))

# ── 10. FATHERS DiD (MECHANISM + FALSIFICATION) ───────────────────────────────

cat("\n--- Section 10: Fathers DiD ---\n")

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
etable(m_fathers,
       keep = "has_young_child",
       signif.code = c("***"=.01,"**"=.05,"*"=.1))

# ── 11. COMPOSITION CHECK: SHARE OF MOTHERS OVER TIME ─────────────────────────

cat("\n--- Section 11: Composition check figure ---\n")

composition <- dt[, .(
  share_mothers = weighted.mean(has_young_child, WTFINL, na.rm = TRUE)
), by = date]
composition[, year_month := as.Date(paste0(substr(date,1,4),"-",substr(date,5,6),"-01"))]

cat("Share of mothers by year (weighted):\n")
print(dt[, .(share = weighted.mean(has_young_child, WTFINL)), by = YEAR][order(YEAR)])

fig_comp <- ggplot(composition, aes(x = year_month, y = share_mothers)) +
  geom_line(colour = "#E07B54", linewidth = 0.8) +
  geom_vline(xintercept = as.Date("2020-04-01"), linetype = "dashed", colour = "grey30") +
  annotate("text", x = as.Date("2020-06-01"),
           y = min(composition$share_mothers) + diff(range(composition$share_mothers)) * 0.85,
           label = "COVID onset", hjust = 0, size = 3, colour = "grey30") +
  scale_y_continuous(labels = scales::percent_format(accuracy = 0.1)) +
  labs(
    title    = "Share of Women with a Child Under 5 Over Time",
    subtitle = "Women aged 18–64, IPUMS CPS 2018–2024\nFlat = no composition change; dip/spike = fertility endogeneity evidence",
    x = NULL, y = "Share with NCHLT5 > 0"
  ) +
  theme_bw(base_size = 12)

ggsave(file.path(FIG_DIR, "fig3_composition_check.pdf"), fig_comp, width = 8, height = 5)
ggsave(file.path(FIG_DIR, "fig3_composition_check.png"), fig_comp, width = 8, height = 5, dpi = 300)
cat("Figure 3 saved.\n")

# ── 12. PLACEBO TEST: FAKE COVID IN APRIL 2018 ────────────────────────────────

cat("\n--- Section 12: Placebo test ---\n")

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
etable(m_placebo,
       keep = "has_young_child",
       signif.code = c("***"=.01,"**"=.05,"*"=.1))

# ── 14. COMBINED TABLE ────────────────────────────────────────────────────────

cat("\n--- Section 14: Combined endogeneity table ---\n")

coef_map2 <- c(
  "pre_covid_child:acute"        = "Pre-COVID mothers × Acute",
  "pre_covid_child:reopen"       = "Pre-COVID mothers × Reopen",
  "pre_covid_child:recovery"     = "Pre-COVID mothers × Recovery (2018–2022)",
  "has_young_child:acute_fake"   = "Mothers × Acute (PLACEBO)",
  "has_young_child:recovery_fake"= "Mothers × Recovery (PLACEBO)",
  "has_young_child:acute"        = "Fathers × Acute",
  "has_young_child:reopen"       = "Fathers × Reopen",
  "has_young_child:recovery"     = "Fathers × Recovery",
  "AGE" = "Age"
)

models_endogeneity <- list(
  "Pre-COVID\ntreatment"    = r_precovid,
  "Placebo\n(fake 2018)"    = m_placebo,
  "Fathers\nDiD"            = m_fathers
)

modelsummary(
  models_endogeneity,
  coef_map = coef_map2,
  stars    = c("*" = .1, "**" = .05, "***" = .01),
  title    = "Endogeneity Checks: Pre-COVID Treatment, Placebo, and Fathers DiD",
  notes    = "LPM with state and year-month FEs. SEs clustered by state. Weights: WTFINL. Pre-COVID treatment column restricted to 2018-2022.",
  output   = file.path(TAB_DIR, "endogeneity_table.tex")
)
modelsummary(
  models_endogeneity,
  coef_map = coef_map2,
  stars    = c("*" = .1, "**" = .05, "***" = .01),
  title    = "Endogeneity Checks: Pre-COVID Treatment, Placebo, and Fathers DiD",
  notes    = "LPM with state and year-month FEs. SEs clustered by state. Weights: WTFINL. Pre-COVID treatment column restricted to 2018-2022.",
  output   = file.path(TAB_DIR, "endogeneity_table.html")
)

cat("Endogeneity table written.\n")
cat("\n=== ALL DONE ===\n")
cat("Figures:", list.files(FIG_DIR), "\n")
cat("Tables :", list.files(TAB_DIR), "\n")
