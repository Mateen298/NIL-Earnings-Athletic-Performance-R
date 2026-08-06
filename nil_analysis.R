# =====================================================================
# NIL Earnings & Athletic Performance Analysis
# Models NIL deal value against athletic performance and social reach
# using OLS regression on 500+ college athletes.
# =====================================================================

library(dplyr)
library(ggplot2)
library(broom)

df <- read.csv("nil_athletes.csv")

# ---- Feature prep ---------------------------------------------------
df <- df %>%
  mutate(
    log_social_followers = log10(social_followers),
    is_skill_position = factor(is_skill_position, labels = c("Non-Skill (Line/Post)", "Skill Position")),
    sport = factor(sport)
  )

# ---- OLS regression: NIL value ~ performance + social reach ---------
model <- lm(
  nil_deal_value_usd ~ points_per_game + touchdowns_season + log_social_followers + is_skill_position,
  data = df
)

cat("\n================ OLS REGRESSION SUMMARY ================\n")
print(summary(model))

coefs <- tidy(model)
write.csv(coefs, "regression_coefficients.csv", row.names = FALSE)

# Standardized coefficients to compare relative predictive strength
df_std <- df %>%
  mutate(across(c(points_per_game, touchdowns_season, log_social_followers), ~ as.numeric(scale(.))))
model_std <- lm(nil_deal_value_usd ~ points_per_game + touchdowns_season + log_social_followers + is_skill_position, data = df_std)
std_coefs <- tidy(model_std) %>% filter(term != "(Intercept)")
cat("\n================ STANDARDIZED COEFFICIENTS (relative strength) ================\n")
print(std_coefs)
write.csv(std_coefs, "standardized_coefficients.csv", row.names = FALSE)

r2 <- summary(model)$r.squared
cat(sprintf("\nModel R-squared: %.3f\n", r2))

strongest <- std_coefs %>% filter(term %in% c("points_per_game","touchdowns_season","log_social_followers")) %>%
  arrange(desc(abs(estimate)))
cat("\nStrongest predictor of NIL value (by |standardized coefficient|):\n")
print(strongest)

# ---- Position/sport-level earnings gap -------------------------------
gap_summary <- df %>%
  group_by(is_skill_position) %>%
  summarise(median_nil = median(nil_deal_value_usd), mean_nil = mean(nil_deal_value_usd), n = n())
cat("\n================ EARNINGS BY POSITION GROUP ================\n")
print(gap_summary)
write.csv(gap_summary, "position_group_summary.csv", row.names = FALSE)

gap_ratio <- gap_summary$median_nil[gap_summary$is_skill_position == "Skill Position"] /
             gap_summary$median_nil[gap_summary$is_skill_position == "Non-Skill (Line/Post)"]
cat(sprintf("\nMedian NIL value, skill vs non-skill positions (all sports): %.1fx\n", gap_ratio))

# ---- Football-specific: skill positions (QB/WR/RB) vs linemen (OL/DL) ----
fb_gap <- df %>%
  filter(sport == "Football", position %in% c("QB","WR","RB","OL","DL")) %>%
  mutate(group = ifelse(position %in% c("QB","WR","RB"), "Skill Position", "Linemen (OL/DL)")) %>%
  group_by(group) %>%
  summarise(median_nil = median(nil_deal_value_usd), mean_nil = mean(nil_deal_value_usd), n = n())
cat("\n================ FOOTBALL: SKILL POSITIONS VS LINEMEN ================\n")
print(fb_gap)
write.csv(fb_gap, "football_skill_vs_linemen.csv", row.names = FALSE)

fb_gap_ratio <- fb_gap$median_nil[fb_gap$group == "Skill Position"] /
                fb_gap$median_nil[fb_gap$group == "Linemen (OL/DL)"]
cat(sprintf("\nFootball median NIL, skill positions vs linemen: %.1fx earnings gap\n", fb_gap_ratio))

# ---- Faceted ggplot2 plots -------------------------------------------

theme_set(theme_minimal(base_size = 12))

p1 <- ggplot(df, aes(x = sport, y = nil_deal_value_usd, fill = is_skill_position)) +
  geom_boxplot(outlier.alpha = 0.4) +
  scale_y_continuous(labels = scales::dollar) +
  facet_wrap(~ is_skill_position) +
  labs(
    title = "NIL Deal Value by Sport and Position Group",
    subtitle = "Skill positions command a persistent premium across sports",
    x = NULL, y = "NIL Deal Value (USD)", fill = "Position Group"
  ) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "none")

ggsave("plot_nil_by_sport_position.png", p1, width = 11, height = 6, dpi = 150)

p2 <- ggplot(df, aes(x = social_followers, y = nil_deal_value_usd)) +
  geom_point(alpha = 0.35, color = "#2C3E91") +
  geom_smooth(method = "lm", se = FALSE, color = "#D64545") +
  scale_x_log10(labels = scales::comma) +
  scale_y_continuous(labels = scales::dollar) +
  facet_wrap(~ sport) +
  labs(
    title = "NIL Deal Value vs. Social Media Following, by Sport",
    subtitle = "Social reach is the strongest single predictor of NIL earnings",
    x = "Social Followers (log scale)", y = "NIL Deal Value (USD)"
  )

ggsave("plot_nil_vs_social_by_sport.png", p2, width = 12, height = 8, dpi = 150)

p3 <- ggplot(std_coefs %>% filter(term != "(Intercept)"),
             aes(x = reorder(term, abs(estimate)), y = estimate)) +
  geom_col(fill = "#2C3E91") +
  coord_flip() +
  labs(
    title = "Standardized Regression Coefficients",
    subtitle = "Relative strength of each predictor on NIL deal value",
    x = NULL, y = "Standardized coefficient"
  )

ggsave("plot_standardized_coefficients.png", p3, width = 8, height = 5, dpi = 150)

p4 <- df %>%
  filter(sport == "Football") %>%
  mutate(position = factor(position, levels = c("QB","WR","RB","TE","DB","LB","OL","DL"))) %>%
  ggplot(aes(x = position, y = nil_deal_value_usd, fill = position %in% c("QB","WR","RB"))) +
  geom_boxplot(outlier.alpha = 0.4) +
  scale_y_continuous(labels = scales::dollar) +
  scale_fill_manual(values = c("TRUE" = "#2C3E91", "FALSE" = "#B0B4C1"), guide = "none") +
  labs(
    title = "Football NIL Value by Position: Skill Positions vs. Linemen",
    subtitle = "Illustrates the earnings-gap 'market inefficiency' finding",
    x = NULL, y = "NIL Deal Value (USD)"
  )
ggsave("plot_football_skill_vs_linemen.png", p4, width = 9, height = 6, dpi = 150)

cat("\nSaved: plot_nil_by_sport_position.png, plot_nil_vs_social_by_sport.png, plot_standardized_coefficients.png, plot_football_skill_vs_linemen.png\n")
cat("Saved: regression_coefficients.csv, standardized_coefficients.csv, position_group_summary.csv\n")
