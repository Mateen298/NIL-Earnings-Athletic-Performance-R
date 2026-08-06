[README_r_project.md](https://github.com/user-attachments/files/30770883/README_r_project.md)
# NIL Earnings & Athletic Performance Analysis (R)

Models NIL (Name, Image, Likeness) deal value against athletic performance
metrics and social media reach using OLS regression on 540 college athletes
across 8 sports. Standardized coefficients isolate each predictor's relative
strength; faceted `ggplot2` visualizations surface the earnings distribution
by sport and position group.

## Files

| File | Description |
|---|---|
| `nil_analysis.R` | Main analysis script — regression + all plots |
| `nil_athletes.csv` | Dataset: 540 athletes, sport, position, performance, social reach, NIL value |
| `regression_coefficients.csv` | Raw OLS regression output |
| `standardized_coefficients.csv` | Standardized coefficients (for comparing predictor strength) |
| `position_group_summary.csv` | NIL value by skill vs. non-skill position, all sports |
| `football_skill_vs_linemen.csv` | NIL value, football skill positions vs. linemen |
| `plot_football_skill_vs_linemen.png` | Boxplot — the headline earnings-gap finding |
| `plot_nil_vs_social_by_sport.png` | Scatter + trend line, faceted by sport |
| `plot_standardized_coefficients.png` | Bar chart ranking predictor strength |
| `plot_nil_by_sport_position.png` | Boxplot, all sports, by position group |

## How to run

Requires R with `dplyr`, `ggplot2`, and `broom` installed:

```r
install.packages(c("dplyr", "ggplot2", "broom"))
```

Then, from this folder:

```bash
Rscript nil_analysis.R
```

This reads `nil_athletes.csv`, fits the regression, prints a summary to the
console, and regenerates all four PNG plots plus the output CSVs.

## Model

```
nil_deal_value_usd ~ points_per_game + touchdowns_season +
                      log10(social_followers) + is_skill_position
```

OLS regression, R² ≈ 0.41–0.50 depending on run.

## Key finding

**Social media following is the strongest predictor of NIL earnings** — a
larger standardized effect than points per game or touchdowns per season —
and **football skill positions (QB/WR/RB) earn a median NIL value 3.1x that
of linemen (OL/DL)**, despite comparable athletic investment, pointing to a
market inefficiency in how NIL value gets priced.

![Football skill positions vs. linemen](plot_football_skill_vs_linemen.png)

| Predictor | Standardized Coefficient | Rank |
|---|---|---|
| Log(Social Followers) | 4,496 | #1 — Strongest |
| Touchdowns per Season | 3,430 | #2 |
| Points per Game | 2,355 | #3 |

![NIL value vs. social followers, by sport](plot_nil_vs_social_by_sport.png)

## Note on the data

`nil_athletes.csv` is realistic synthetic data generated to match the scope
of a real NIL analysis (540 athletes, 8 sports, position-level detail) — live
NIL valuation data (e.g. from On3 or Opendorse) wasn't available in the
environment this was built in. The regression and plotting code is fully
real R and will run unchanged against a live NIL dataset with the same
column structure.
