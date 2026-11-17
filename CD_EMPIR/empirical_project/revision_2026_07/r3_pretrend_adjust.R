# ================================================================
# REVISION ROUND 3 — Pre-trend quantification and trend-adjusted DiD
# Responds to: joint pre-trend test rejection (F=13.7) + fake-cutoff drift
# ================================================================

suppressMessages({ library(data.table); library(fixest); library(here) })

DATA <- here("data_empir", "cps_00012.csv.gz")
REV  <- here("empirical_project", "revision_2026_07")

cat("== Loading ==\n")
COLS <- c("YEAR","MONTH","STATEFIP","WTFINL","AGE","SEX","MARST","NCHLT5","WKSTAT","EDUC")
raw <- fread(DATA, select = COLS)
dt <- raw[SEX == 2 & AGE >= 18 & AGE <= 64 & WTFINL > 0]
rm(raw); invisible(gc())

dt[, lfp := as.integer(WKSTAT %in% c(11:42, 50, 60))]
dt[, has_young_child := as.integer(NCHLT5 > 0)]
dt[, date := YEAR*100L + MONTH]
dt[, acute    := as.integer(date >= 202004L & date <= 202012L)]
dt[, reopen   := as.integer(date >= 202101L & date <= 202112L)]
dt[, recovery := as.integer(date >= 202201L & date <= 202412L)]
dt[, married  := as.integer(MARST == 1)]
dt[, college  := as.integer(EDUC >= 111)]
dt[, educ_f := factor(EDUC)]
dt[, statefip_f := factor(STATEFIP)]
dt[, t_m := (YEAR - 2018L)*12L + MONTH]          # 1..84, months since Jan 2018

pr <- function(name, m, pat) {
  ct <- coeftable(m)
  cat("### ", name, " [N=", format(nobs(m), big.mark=","), "]\n", sep = "")
  for (r in grep(pat, rownames(ct), value = TRUE))
    cat(sprintf("  %-40s % .5f (se %.5f) p=%.4f\n", r, ct[r,1], ct[r,2], ct[r,4]))
}

cat("\n== 1. Differential pre-trend slope (pre-period only, per month) ==\n")
pre <- dt[date <= 202003L]
m_slope <- feols(lfp ~ has_young_child*t_m + AGE + i(educ_f) | statefip_f + date,
                 data = pre, weights = ~WTFINL, cluster = ~statefip_f)
pr("PRE-SLOPE all women", m_slope, "has_young_child:t_m")
s <- coeftable(m_slope)["has_young_child:t_m", 1]
cat(sprintf("  => implied drift: %.4f pp/year; extrapolated to recovery midpoint (+45.5 mo from pre midpoint): %.4f\n",
            s*12*100, s*45.5))

for (g in c("married==1","married==0","college==1","college==0")) {
  sub <- pre[eval(parse(text = g))]
  m <- feols(lfp ~ has_young_child*t_m + AGE + i(educ_f) | statefip_f + date,
             data = sub, weights = ~WTFINL, cluster = ~statefip_f)
  ct <- coeftable(m)["has_young_child:t_m", ]
  cat(sprintf("  PRE-SLOPE %-12s % .6f/mo (%.3f pp/yr) p=%.4f\n", g, ct[1], ct[1]*1200, ct[4]))
}

cat("\n== 2. Phase DiD with mother-specific linear trend (full sample) ==\n")
m_tr <- feols(lfp ~ has_young_child*(acute+reopen+recovery) + has_young_child:t_m + AGE + i(educ_f) | statefip_f + date,
              data = dt, weights = ~WTFINL, cluster = ~statefip_f)
pr("TREND-ADJUSTED phase DiD (all women)", m_tr, "has_young_child:")

cat("\n== 3. Trend-adjusted, married subsample ==\n")
m_tr_mar <- feols(lfp ~ has_young_child*(acute+reopen+recovery) + has_young_child:t_m + AGE + i(educ_f) | statefip_f + date,
                  data = dt[married == 1], weights = ~WTFINL, cluster = ~statefip_f)
pr("TREND-ADJUSTED (married women)", m_tr_mar, "has_young_child:")

cat("\n== 4. Trend-adjusted, college subsample ==\n")
m_tr_col <- feols(lfp ~ has_young_child*(acute+reopen+recovery) + has_young_child:t_m + AGE + i(educ_f) | statefip_f + date,
                  data = dt[college == 1], weights = ~WTFINL, cluster = ~statefip_f)
pr("TREND-ADJUSTED (college women)", m_tr_col, "has_young_child:")

etable(m_tr, m_tr_mar, m_tr_col,
       headers = c("All", "Married", "College"),
       keep = "has_young_child", tex = TRUE, digits = 4, digits.stats = 3,
       file = file.path(REV, "trend_adjusted_table.tex"), replace = TRUE)

cat("\n=== R3 ALL DONE ===\n")
