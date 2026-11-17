# ================================================================
# REVISION ROUND 4 — When did the pre-COVID convergence happen?
# Splits the differential pre-slope: 2018 vs 2019-Mar2020.
# If the drift is a 2018 phenomenon that plateaued in 2019, linear
# extrapolation to 2022-24 is too aggressive.
# ================================================================

suppressMessages({ library(data.table); library(fixest); library(here) })

DATA <- here("data_empir", "cps_00012.csv.gz")
COLS <- c("YEAR","MONTH","STATEFIP","WTFINL","AGE","SEX","MARST","NCHLT5","WKSTAT","EDUC")
raw <- fread(DATA, select = COLS)
dt <- raw[SEX == 2 & AGE >= 18 & AGE <= 64 & WTFINL > 0]
rm(raw); invisible(gc())

dt[, lfp := as.integer(WKSTAT %in% c(11:42, 50, 60))]
dt[, has_young_child := as.integer(NCHLT5 > 0)]
dt[, date := YEAR*100L + MONTH]
dt[, married := as.integer(MARST == 1)]
dt[, college := as.integer(EDUC >= 111)]
dt[, educ_f := factor(EDUC)]
dt[, statefip_f := factor(STATEFIP)]
dt[, t_m := (YEAR - 2018L)*12L + MONTH]

pre <- dt[date <= 202003L]

slope <- function(data, label) {
  m <- feols(lfp ~ has_young_child*t_m + AGE + i(educ_f) | statefip_f + date,
             data = data, weights = ~WTFINL, cluster = ~statefip_f)
  ct <- coeftable(m)["has_young_child:t_m", ]
  cat(sprintf("  %-38s % .6f/mo (%+.3f pp/yr)  p=%.4f  [N=%s]\n",
              label, ct[1], ct[1]*1200, ct[4], format(nobs(m), big.mark=",")))
  invisible(ct)
}

cat("== Differential pre-slope by window ==\n")
cat("--- All women ---\n")
slope(pre,                        "Full pre-period (Jan18-Mar20)")
slope(pre[YEAR == 2018],          "2018 only")
slope(pre[date >= 201901L],       "Jan 2019 - Mar 2020")

cat("--- Married women ---\n")
slope(pre[married == 1],                  "Full pre-period")
slope(pre[married == 1 & YEAR == 2018],   "2018 only")
slope(pre[married == 1 & date >= 201901L],"Jan 2019 - Mar 2020")

cat("--- College women ---\n")
slope(pre[college == 1],                  "Full pre-period")
slope(pre[college == 1 & YEAR == 2018],   "2018 only")
slope(pre[college == 1 & date >= 201901L],"Jan 2019 - Mar 2020")

cat("\n== Joint pre-trend test using only 2019-Mar2020 leads ==\n")
dt[, rel_time := (YEAR - 2020L)*12L + (MONTH - 4L)]
dt19 <- dt[date <= 202003L & date >= 201901L]
es19 <- feols(lfp ~ has_young_child + i(rel_time, has_young_child, ref = -1) + AGE + i(educ_f) | statefip_f + date,
              data = dt19, weights = ~WTFINL, cluster = ~statefip_f)
w19 <- wald(es19, keep = "rel_time::-", print = FALSE)
cat(sprintf("Joint Wald, leads tau=-15..-2 (2019 sample): F = %.3f, p = %.5f\n", w19$stat, w19$p))

cat("\n=== R4 ALL DONE ===\n")
