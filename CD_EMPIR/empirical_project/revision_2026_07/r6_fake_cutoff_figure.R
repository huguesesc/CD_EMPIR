# Fake-cutoff distribution figure (from fake_cutoffs.csv produced by r1)
suppressMessages({ library(data.table); library(ggplot2); library(here) })

REV <- here("empirical_project", "revision_2026_07")
FIG_DIR <- here("empirical_project", "output", "figures")
fake <- fread(file.path(REV, "fake_cutoffs.csv"))
fake[, cutoff_date := as.Date(paste0(substr(cutoff,1,4), "-", substr(cutoff,5,6), "-01"))]
fake[, `:=`(ci_lo = coef - 1.96*se, ci_hi = coef + 1.96*se)]

fig <- ggplot(fake, aes(x = cutoff_date, y = coef)) +
  geom_hline(yintercept = 0, colour = "grey60") +
  geom_hline(yintercept = 0.016, colour = "#B2432F", linetype = "dashed", linewidth = 0.7) +
  annotate("text", x = min(fake$cutoff_date), y = 0.0172,
           label = "Actual recovery estimate (+0.016)", hjust = 0, size = 3.1, colour = "#B2432F") +
  geom_errorbar(aes(ymin = ci_lo, ymax = ci_hi), width = 12, colour = "#4C72B0", alpha = 0.7) +
  geom_point(size = 2, colour = "#4C72B0") +
  scale_x_date(date_labels = "%b %Y", date_breaks = "2 months") +
  labs(
    title    = "Placebo Cutoffs: Fake Post-Shock Coefficients, 2018–2019",
    subtitle = "Simple DiD estimated with a fake onset at each month; 95% CI, SEs clustered by state",
    x = "Fake shock month", y = "Mothers × fake post coefficient"
  ) +
  theme_bw(base_size = 12)

ggsave(file.path(FIG_DIR, "fig4_fake_cutoffs.pdf"), fig, width = 8, height = 4.5)
ggsave(file.path(FIG_DIR, "fig4_fake_cutoffs.png"), fig, width = 8, height = 4.5, dpi = 300)
cat("fig4_fake_cutoffs saved.\n")
