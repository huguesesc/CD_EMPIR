# ================================================================
# REVISION ROUND 1 — Tier-1/Tier-2 fixes from fable5_audit/
# Control-group alternatives, pre-trend joint test, fake-cutoff
# distribution, new robustness set, triple difference, figures relabel
# ================================================================

suppressMessages({
  library(data.table); library(fixest); library(ggplot2); library(here)
})

DATA    <- here("data_empir", "cps_00012.csv.gz")
REV     <- here("empirical_project", "revision_2026_07")
FIG_DIR <- here("empirical_project", "output", "figures")
dir.create(REV, recursive = TRUE, showWarnings = FALSE)

cat("== Loading data ==\n")
COLS <- c("YEAR","MONTH","STATEFIP","WTFINL","AGE","SEX","MARST",
          "NCHLT5","NCHILD","YNGCH","WKSTAT","EDUC")
raw <- fread(DATA, select = COLS)
dt  <- raw[SEX == 2 & AGE >= 18 & AGE <= 64 & WTFINL > 0]
rm(raw); invisible(gc())
cat("Women 18-64, WTFINL>0:", nrow(dt), "\n")

# — constructions (identical to analysis.R) —
dt[, lfp             := as.integer(WKSTAT %in% c(11:42, 50, 60))]
dt[, emp             := as.integer(WKSTAT %in% 11:42)]
dt[, has_young_child := as.integer(NCHLT5 > 0)]
dt[, date            := YEAR * 100L + MONTH]
dt[, acute           := as.integer(date >= 202004L & date <= 202012L)]
dt[, reopen          := as.integer(date >= 202101L & date <= 202112L)]
dt[, recovery        := as.integer(date >= 202201L & date <= 202412L)]
dt[, married         := as.integer(MARST == 1)]
dt[, educ_f          := factor(EDUC)]
dt[, statefip_f      := factor(STATEFIP)]
# — new constructions —
dt[, true_childless   := as.integer(NCHILD == 0)]
dt[, older_child_only := as.integer(NCHLT5 == 0 & NCHILD > 0)]
dt[, child_u6         := as.integer(YNGCH <= 5)]   # youngest own child aged 0-5

run <- function(data, fml) feols(fml, data = data, weights = ~WTFINL, cluster = ~statefip_f)
FML  <- lfp ~ has_young_child*(acute+reopen+recovery) + AGE + i(educ_f) | statefip_f + date
FML6 <- lfp ~ child_u6*(acute+reopen+recovery)        + AGE + i(educ_f) | statefip_f + date
FMLE <- emp ~ has_young_child*(acute+reopen+recovery) + AGE + i(educ_f) | statefip_f + date
FMLX <- lfp ~ has_young_child*(reopen+recovery)       + AGE + i(educ_f) | statefip_f + date

report <- function(name, m, pat = "has_young_child:|child_u6:") {
  ct <- coeftable(m)
  rows <- grep(pat, rownames(ct), value = TRUE)
  cat("\n### ", name, "  [N=", format(nobs(m), big.mark=","), "]\n", sep = "")
  for (r in rows) cat(sprintf("  %-45s % .4f  (se %.4f)  p=%.4f\n",
                              r, ct[r,1], ct[r,2], ct[r,4]))
}

cat("\n== T1.1 Control-group alternatives ==\n")
m_base   <- run(dt, FML)
report("BASELINE (control = all women w/o child <5)", m_base)

m_truech <- run(dt[has_young_child == 1 | true_childless == 1], FML)
report("CONTROL = TRUE CHILDLESS (NCHILD == 0)", m_truech)

m_older  <- run(dt[has_young_child == 1 | older_child_only == 1], FML)
report("CONTROL = OLDER-CHILD-ONLY (NCHLT5==0 & NCHILD>0)", m_older)

cat("\n== T2 robustness set ==\n")
m_age    <- run(dt[AGE >= 25 & AGE <= 50], FML)
report("AGE 25-50", m_age)

m_emp    <- run(dt, FMLE)
report("EMPLOYMENT OUTCOME", m_emp)

m_u6     <- run(dt, FML6)
report("TREATMENT = CHILD < 6 (YNGCH<=5)", m_u6)

m_no20   <- run(dt[YEAR != 2020], FMLX)
report("EXCLUDING 2020", m_no20)

m_1822   <- run(dt[YEAR <= 2022], FML)
report("BASELINE SPEC ON 2018-2022 WINDOW (decomposition)", m_1822)

cat("\n== T2.5 Triple difference (mother x phase x college) ==\n")
dt[, college := as.integer(EDUC >= 111)]
m_ddd <- feols(lfp ~ has_young_child*(acute+reopen+recovery)*college + AGE + i(educ_f) | statefip_f + date,
               data = dt, weights = ~WTFINL, cluster = ~statefip_f)
ct <- coeftable(m_ddd)
rows <- grep("has_young_child", rownames(ct), value = TRUE)
cat("### TRIPLE DIFF  [N=", format(nobs(m_ddd), big.mark=","), "]\n", sep = "")
for (r in rows) cat(sprintf("  %-45s % .4f  (se %.4f)  p=%.4f\n", r, ct[r,1], ct[r,2], ct[r,4]))

cat("\n== T1.2 Event study + joint pre-trend test ==\n")
dt[, rel_time := (YEAR - 2020L) * 12L + (MONTH - 4L)]
es <- feols(lfp ~ has_young_child + i(rel_time, has_young_child, ref = -1) + AGE + i(educ_f) | statefip_f + date,
            data = dt, weights = ~WTFINL, cluster = ~statefip_f)
w <- wald(es, keep = "rel_time::-", print = FALSE)
cat(sprintf("Joint Wald test, all %d leads (tau=-27..-2): F = %.3f, p = %.5f (df1=%d, df2=%.0f)\n",
            w$df1, w$stat, w$p, w$df1, w$df2))

# event-study figure with corrected labels
es_coefs <- as.data.table(coeftable(es), keep.rownames = "term")[grepl("rel_time::", term)]
es_coefs[, rel_time := as.integer(gsub(".*rel_time::(-?[0-9]+):.*", "\\1", term))]
setnames(es_coefs, c("Estimate", "Std. Error"), c("coef", "se"))
es_coefs[, `:=`(ci_lo = coef - 1.96*se, ci_hi = coef + 1.96*se)]
es_plot <- rbind(es_coefs[, .(rel_time, coef, se, ci_lo, ci_hi)],
                 data.table(rel_time = -1L, coef = 0, se = 0, ci_lo = 0, ci_hi = 0))
setorder(es_plot, rel_time)
fwrite(es_plot, file.path(REV, "event_study_coefs.csv"))

fig2 <- ggplot(es_plot, aes(x = rel_time, y = coef)) +
  geom_hline(yintercept = 0, colour = "grey50") +
  geom_vline(xintercept = -0.5, linetype = "dashed", colour = "grey30") +
  geom_ribbon(aes(ymin = ci_lo, ymax = ci_hi), alpha = 0.2, fill = "#4C72B0") +
  geom_line(colour = "#4C72B0", linewidth = 0.8) +
  geom_point(colour = "#4C72B0", size = 1.5) +
  annotate("text", x = -0.5, y = max(es_plot$ci_hi, na.rm = TRUE) * 0.9,
           label = "COVID onset", hjust = 1.1, size = 3, colour = "grey30") +
  labs(title    = "Event Study: Monthly DiD Coefficients",
       subtitle = sprintf("Effect on LFP: mothers vs women without young children (ref = Mar 2020)\n95%% CI, SEs clustered by state. Joint pre-trend test: F = %.2f, p = %.3f", w$stat, w$p),
       x = "Months relative to Apr 2020",
       y = "β (LFP gap relative to reference)") +
  theme_bw(base_size = 12)
ggsave(file.path(FIG_DIR, "fig2_event_study.pdf"), fig2, width = 9, height = 5)
ggsave(file.path(FIG_DIR, "fig2_event_study.png"), fig2, width = 9, height = 5, dpi = 300)
cat("Figure 2 regenerated with corrected labels + joint test.\n")

cat("\n== T1.2b Fake-cutoff distribution (2018-2019 sample) ==\n")
dt1819 <- dt[YEAR <= 2019]
cutoffs <- c(201807:201812, 201901:201906)
fake <- rbindlist(lapply(cutoffs, function(cm) {
  dt1819[, fake_post := as.integer(date >= cm)]
  f <- feols(lfp ~ has_young_child*fake_post + AGE + i(educ_f) | statefip_f + date,
             data = dt1819, weights = ~WTFINL, cluster = ~statefip_f)
  ct <- coeftable(f)["has_young_child:fake_post", ]
  data.table(cutoff = cm, coef = ct[1], se = ct[2], p = ct[4])
}))
print(fake)
fwrite(fake, file.path(REV, "fake_cutoffs.csv"))
cat(sprintf("Fake-cutoff coefs: mean %.4f, min %.4f, max %.4f; %d of %d significant at 5%%\n",
            mean(fake$coef), min(fake$coef), max(fake$coef), sum(fake$p < .05), nrow(fake)))

cat("\n== Figure 1 relabel ==\n")
monthly_lfp <- dt[, .(lfp_w = weighted.mean(lfp, WTFINL, na.rm = TRUE)), by = .(date, has_young_child)]
monthly_lfp[, group := ifelse(has_young_child == 1, "Mothers (child < 5)", "Women without child < 5")]
monthly_lfp[, year_month := as.Date(paste0(substr(date,1,4), "-", substr(date,5,6), "-01"))]
fig1 <- ggplot(monthly_lfp, aes(x = year_month, y = lfp_w, colour = group)) +
  geom_line(linewidth = 0.8) +
  geom_vline(xintercept = as.Date("2020-04-01"), linetype = "dashed", colour = "grey30") +
  annotate("text", x = as.Date("2020-05-01"), y = 0.92,
           label = "COVID onset\n(Apr 2020)", hjust = 0, size = 3, colour = "grey30") +
  scale_y_continuous(labels = scales::percent_format(accuracy = 1), limits = c(0.55, 0.95)) +
  scale_colour_manual(values = c("Mothers (child < 5)"      = "#E07B54",
                                 "Women without child < 5"  = "#4C72B0")) +
  labs(title    = "Labour Force Participation: Mothers vs Women without Young Children",
       subtitle = "Women aged 18–64, IPUMS CPS 2018–2024",
       x = NULL, y = "LFP rate", colour = NULL) +
  theme_bw(base_size = 12) + theme(legend.position = "bottom")
ggsave(file.path(FIG_DIR, "fig1_lfp_trends.pdf"), fig1, width = 8, height = 5)
ggsave(file.path(FIG_DIR, "fig1_lfp_trends.png"), fig1, width = 8, height = 5, dpi = 300)
cat("Figure 1 regenerated with corrected labels.\n")

cat("\n== Extended summary statistics (control decomposition) ==\n")
sumstat <- function(data, label) {
  pre  <- data[date < 202004L]; post <- data[date >= 202004L]
  data.table(Group = label, N_pre = nrow(pre), N_post = nrow(post),
             LFP_pre  = weighted.mean(pre$lfp,  pre$WTFINL),
             LFP_post = weighted.mean(post$lfp, post$WTFINL),
             Age  = weighted.mean(data$AGE, data$WTFINL),
             Married = weighted.mean(data$married, data$WTFINL))
}
ss <- rbind(
  sumstat(dt,                          "All women 18-64"),
  sumstat(dt[has_young_child == 1],    "Mothers (child < 5)"),
  sumstat(dt[has_young_child == 1 & married == 1], "  Married mothers"),
  sumstat(dt[has_young_child == 1 & married == 0], "  Non-married mothers"),
  sumstat(dt[has_young_child == 0],    "Women without child < 5"),
  sumstat(dt[true_childless == 1],     "  No own children in hh"),
  sumstat(dt[older_child_only == 1],   "  Own children, none < 5"))
ss[, (4:7) := lapply(.SD, round, 4), .SDcols = 4:7]
print(ss)
fwrite(ss, file.path(REV, "summary_stats_extended.csv"))

cat("\n== Export regression tables (tex) ==\n")
etable(m_base, m_truech, m_older,
       headers = c("Baseline", "True childless", "Older-child ctrl"),
       keep = "has_young_child|AGE", tex = TRUE, digits = 4, digits.stats = 3,
       file = file.path(REV, "control_group_table.tex"), replace = TRUE)
etable(m_age, m_truech, m_emp, m_u6, m_no20,
       headers = c("Age 25-50", "True childless", "Employment", "Child<6", "Excl. 2020"),
       keep = "has_young_child|child_u6", tex = TRUE, digits = 4, digits.stats = 3,
       file = file.path(REV, "new_robustness_table.tex"), replace = TRUE)

cat("\n=== R1 ALL DONE ===\n")
