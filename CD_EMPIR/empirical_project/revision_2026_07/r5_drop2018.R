# ================================================================
# REVISION ROUND 5 — Phase DiD with 2019-only baseline (drop 2018)
# If the 2018 convergence drift inflates the pre-period baseline,
# dropping 2018 gives a cleaner (post-drift) reference.
# ================================================================

suppressMessages({ library(data.table); library(fixest); library(here) })

DATA <- here("data_empir", "cps_00012.csv.gz")
REV  <- here("empirical_project", "revision_2026_07")
COLS <- c("YEAR","MONTH","STATEFIP","WTFINL","AGE","SEX","MARST","NCHLT5","NCHILD","WKSTAT","EDUC")
raw <- fread(DATA, select = COLS)
dt <- raw[SEX == 2 & AGE >= 18 & AGE <= 64 & WTFINL > 0 & YEAR >= 2019]
rm(raw); invisible(gc())

dt[, lfp := as.integer(WKSTAT %in% c(11:42, 50, 60))]
dt[, has_young_child := as.integer(NCHLT5 > 0)]
dt[, date := YEAR*100L + MONTH]
dt[, acute    := as.integer(date >= 202004L & date <= 202012L)]
dt[, reopen   := as.integer(date >= 202101L & date <= 202112L)]
dt[, recovery := as.integer(date >= 202201L & date <= 202412L)]
dt[, married := as.integer(MARST == 1)]
dt[, college := as.integer(EDUC >= 111)]
dt[, true_childless := as.integer(NCHILD == 0)]
dt[, educ_f := factor(EDUC)]
dt[, statefip_f := factor(STATEFIP)]

FML <- lfp ~ has_young_child*(acute+reopen+recovery) + AGE + i(educ_f) | statefip_f + date
run <- function(data) feols(FML, data = data, weights = ~WTFINL, cluster = ~statefip_f)
pr <- function(name, m) {
  ct <- coeftable(m)
  cat("### ", name, " [N=", format(nobs(m), big.mark=","), "]\n", sep = "")
  for (r in grep("has_young_child:", rownames(ct), value = TRUE))
    cat(sprintf("  %-35s % .4f (se %.4f) p=%.4f\n", r, ct[r,1], ct[r,2], ct[r,4]))
}

cat("== Phase DiD, pre-period = Jan 2019 - Mar 2020 only ==\n")
m_all <- run(dt);                                   pr("ALL WOMEN (2019 baseline)", m_all)
m_tc  <- run(dt[has_young_child==1 | true_childless==1]); pr("TRUE-CHILDLESS CONTROL (2019 baseline)", m_tc)
m_mar <- run(dt[married == 1]);                     pr("MARRIED (2019 baseline)", m_mar)
m_col <- run(dt[college == 1]);                     pr("COLLEGE (2019 baseline)", m_col)

etable(m_all, m_tc, m_mar, m_col,
       headers = c("All", "True childless", "Married", "College"),
       keep = "has_young_child", tex = TRUE, digits = 4, digits.stats = 3,
       file = file.path(REV, "drop2018_table.tex"), replace = TRUE)
cat("\n=== R5 ALL DONE ===\n")
