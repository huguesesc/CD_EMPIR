# ================================================================
# REVISION ROUND 2 — Mechanism: WFH validation rerun + telework margins
# ================================================================

suppressMessages({ library(data.table); library(fixest); library(here) })

DATA <- here("data_empir", "cps_00012.csv.gz")
WFH  <- here("data_empir", "occupations_workathome.csv")
REV  <- here("empirical_project", "revision_2026_07")
dir.create(REV, recursive = TRUE, showWarnings = FALSE)

cat("== T1.4 WFH proxy validation (rerun) ==\n")
wfh <- fread(WFH)
wfh[, soc2 := substr(onetsoccode, 1, 2)]
wfh_by_soc2 <- wfh[, .(wfh_score = mean(teleworkable)), by = soc2]
high_wfh_soc2 <- wfh_by_soc2[wfh_score >= 0.5, soc2]
cat("High-WFH SOC2 groups:", paste(sort(high_wfh_soc2), collapse = ", "), "\n")
print(wfh_by_soc2[order(soc2)])

occ_to_soc2 <- function(occ) {
  fcase(
    occ >= 10   & occ <= 430,  "11", occ >= 500  & occ <= 730,  "13",
    occ >= 800  & occ <= 950,  "15", occ >= 1000 & occ <= 1240, "17",
    occ >= 1300 & occ <= 1560, "19", occ >= 1600 & occ <= 1960, "21",
    occ >= 2000 & occ <= 2060, "23", occ >= 2100 & occ <= 2160, "25",
    occ >= 2200 & occ <= 2550, "27", occ >= 3000 & occ <= 3540, "29",
    occ >= 3600 & occ <= 3650, "31", occ >= 3700 & occ <= 3950, "33",
    occ >= 4000 & occ <= 4150, "35", occ >= 4200 & occ <= 4250, "37",
    occ >= 4300 & occ <= 4650, "39", occ >= 4700 & occ <= 4965, "41",
    occ >= 5000 & occ <= 5940, "43", occ >= 6005 & occ <= 6130, "45",
    occ >= 6200 & occ <= 6940, "47", occ >= 7000 & occ <= 7630, "49",
    occ >= 7700 & occ <= 8965, "51", occ >= 9000 & occ <= 9750, "53",
    default = NA_character_)
}

COLS <- c("YEAR","MONTH","STATEFIP","WTFINL","AGE","SEX","NCHLT5","WKSTAT","EDUC","OCC2010","TELWRKHR")
raw <- fread(DATA, select = COLS)
dt <- raw[SEX == 2 & AGE >= 18 & AGE <= 64 & WTFINL > 0]
rm(raw); invisible(gc())

val <- dt[OCC2010 != 9999L]
val[, soc2     := occ_to_soc2(OCC2010)]
val[, high_wfh := as.integer(soc2 %in% high_wfh_soc2)]
val[, college  := as.integer(EDUC >= 111)]
p_hi <- weighted.mean(val[high_wfh == 1, college], val[high_wfh == 1, WTFINL])
p_lo <- weighted.mean(val[high_wfh == 0, college], val[high_wfh == 0, WTFINL])
cat(sprintf("VALIDATION: college share high-WFH = %.1f%% | low-WFH = %.1f%% | gap = %.1f pp\n",
            100*p_hi, 100*p_lo, 100*(p_hi - p_lo)))

cat("\n== T1.3 Telework: both margins (employed women, Oct 2022 - Dec 2024) ==\n")
dt[, lfp     := as.integer(WKSTAT %in% c(11:42, 50, 60))]
dt[, emp     := as.integer(WKSTAT %in% 11:42)]
dt[, has_young_child := as.integer(NCHLT5 > 0)]
dt[, date    := YEAR * 100L + MONTH]
dt[, educ_f  := factor(EDUC)]
dt[, statefip_f := factor(STATEFIP)]
dt[, college := as.integer(EDUC >= 111)]
dt[, tele_any := as.integer(!is.na(TELWRKHR) & TELWRKHR > 0 & TELWRKHR < 997)]
dt[, tele_hrs := fifelse(!is.na(TELWRKHR) & TELWRKHR < 997, as.numeric(TELWRKHR), NA_real_)]

empl <- dt[emp == 1 & date >= 202210L]
cat("Employed women, Oct 2022+ :", nrow(empl), "\n")
cat(sprintf("Raw telework-any: mothers %.2f%% | others %.2f%%\n",
    100*weighted.mean(empl[has_young_child==1, tele_any], empl[has_young_child==1, WTFINL]),
    100*weighted.mean(empl[has_young_child==0, tele_any], empl[has_young_child==0, WTFINL])))

m_ext <- feols(tele_any ~ has_young_child + AGE + i(educ_f) | statefip_f + date,
               data = empl, weights = ~WTFINL, cluster = ~statefip_f)
m_ext_col <- feols(tele_any ~ has_young_child*college + AGE + i(educ_f) | statefip_f + date,
                   data = empl, weights = ~WTFINL, cluster = ~statefip_f)
telew <- empl[tele_any == 1 & !is.na(tele_hrs)]
m_int <- feols(tele_hrs ~ has_young_child + AGE + i(educ_f) | statefip_f + date,
               data = telew, weights = ~WTFINL, cluster = ~statefip_f)

pr <- function(name, m, pat = "has_young_child") {
  ct <- coeftable(m)
  cat("### ", name, " [N=", format(nobs(m), big.mark=","), "]\n", sep = "")
  for (r in grep(pat, rownames(ct), value = TRUE))
    cat(sprintf("  %-35s % .4f (se %.4f) p=%.4f\n", r, ct[r,1], ct[r,2], ct[r,4]))
}
pr("EXTENSIVE: P(telework) conditional", m_ext)
pr("EXTENSIVE x COLLEGE", m_ext_col)
pr("INTENSIVE: hours | teleworking", m_int)

cat(sprintf("Raw hours | teleworking: mothers %.2f | others %.2f\n",
    weighted.mean(telew[has_young_child==1, tele_hrs], telew[has_young_child==1, WTFINL]),
    weighted.mean(telew[has_young_child==0, tele_hrs], telew[has_young_child==0, WTFINL])))

etable(m_ext, m_ext_col, m_int,
       headers = c("Any telework", "Any telework x college", "Hours | teleworking"),
       keep = "has_young_child|college", tex = TRUE, digits = 4, digits.stats = 3,
       file = file.path(REV, "telework_table.tex"), replace = TRUE)

cat("\n=== R2 ALL DONE ===\n")
