# Statistical Analysis & Modeling Report (Jamovi)

* **Dataset:** `vw_olist_order_mart` ($N = 95,824$ delivered orders)
* **Statistical Software:** jamovi 2.7.41.0 (Spearman's Rank Correlation, Binomial Logistic Regression, Welch's One-Way ANOVA); all three analyses replicated in Python (scipy, statsmodels, pingouin) with identical results — see [`../notebooks/python_replication.ipynb`](../notebooks/python_replication.ipynb)
* **Target Variable:** `has_1_star_review` (Binary: `1` = 1-Star Review, `0` = 2–5 Star Review)

---

## 1. Non-Parametric Correlation & Multicollinearity Check

Because e-commerce operational metrics (`days_late`, `gmv_total`, `freight_ratio`) are heavily right-skewed and non-normal, **Spearman's Rank Correlation ($\rho$)** was used to evaluate monotonic associations and check for multicollinearity prior to regression modeling.

| Variable Pair | Spearman $\rho$ | $p$-value | Analytical Implication |
| :--- | :---: | :---: | :--- |
| **Days Late** vs. **1-Star Review** | **0.401** | < .001 | Strongest univariate driver; directly corroborates the "Day-4 Review Cliff". |
| **Multi-Item Order** vs. **1-Star Review** | **0.129** | < .001 | Significant positive association with negative customer reviews. |
| **Multi-Item Order** vs. **Days Late** | **-0.020** | < .001 | Near-zero correlation; multi-item dissatisfaction is **independent** of shipping speed. |
| **Order Value (Log GMV)** vs. **Freight Ratio** | **-0.706** | < .001 | Strong negative correlation; lower-priced items carry disproportionately higher freight ratios. |
| **Freight Ratio** vs. **1-Star Review** | **0.009** | .007 | Appears negligible univariately due to a **Suppression Effect** from Order Value (`Log GMV`). |
| **RJ State** vs. **Cross-State Transit** | **0.225** | < .001 | Rio de Janeiro orders rely heavily on cross-state fulfillment, compounding logistics exposure. |
| **Order Value (Log GMV)** vs. **Multi-Item Order** | **0.220** | < .001 | Multi-item baskets naturally carry higher total order values. |

> **Why Multivariate Modeling Is Essential:** Relying solely on univariate correlations would falsely dismiss Freight Ratio ($\rho = 0.009$) due to its strong inverse relationship with Order Value ($\rho = -0.706$), and would fail to separate Rio de Janeiro's non-delay service risk from its cross-state transit exposure.

---

## 2. Binomial Logistic Regression (1-Star Review Drivers)

A **Binomial Logistic Regression** model was fitted to quantify the independent effect (**Odds Ratio, OR** with 95% Confidence Intervals) of each operational, geographic, and commercial factor while controlling for confounding variables. All 7 predictors are statistically significant ($95\%$ CI excludes $1.00$).

| Predictor | Estimate (Log-Odds) | $Z$ | $p$-value | Odds Ratio (OR) | 95% CI (Lower – Upper) | Odds Impact | Risk Level |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Multi-Item Order** (`is_multi_item`) | 1.11554 | 33.94 | < .001 | **3.05** | 2.86 – 3.25 | **+205.1%** | High |
| **RJ State** (`is_rj`) | 0.27592 | 8.48 | < .001 | **1.32** | 1.24 – 1.40 | **+31.8%** | High |
| **Order Value** (`log_gmv`) | 0.16682 | 7.82 | < .001 | **1.18** | 1.13 – 1.23 | **+18.2%** | Medium |
| **Delay Duration (+1 Day)** (`days_late`) | 0.16347 | 26.83 | < .001 | **1.18** | 1.16 – 1.19 | **+17.8% / day** | High |
| **Cross-State Transit** (`is_cross_state`) | 0.12964 | 4.52 | < .001 | **1.14** | 1.08 – 1.20 | **+13.8%** | Medium |
| **Freight Ratio (+10 pp)** (`freight_ratio_10pct`) | 0.04131 | 2.96 | .003 | **1.04** | 1.01 – 1.07 | **+4.2%** | Low |
| **Delay × Freight Ratio** (Interaction) | 0.00872 | 3.50 | < .001 | **1.01** | 1.00 – 1.01 | **+0.9%** | Low |

*(Exact 4-decimal values are archived in [`../data/olist_logit_or.csv`](../data/olist_logit_or.csv).)*

**Model fit:** McFadden's pseudo $R^2 = 0.116$ (log-likelihood $= -27{,}153$ vs. null $= -30{,}704$). This is a reasonable fit for order-level behavioural data, where many drivers of review scores (product quality, personal expectations) are not observed; the odds ratios above remain precisely estimated.

---

## 3. Product Category Delay Check (Welch's One-Way ANOVA)

To verify whether delivery delays are concentrated in specific product categories, a **Welch's One-Way ANOVA** (robust to unequal variances) was conducted across the top 12 product categories, followed by **Games-Howell Post-Hoc** pairwise comparisons.

* **Welch's ANOVA Result:** $F(11, 23322) = 8.31, p < .001$
* **Post-Hoc Finding:** While statistically significant due to large sample size, the maximum pairwise mean difference across all 12 categories is only **1.19 days** (`auto` vs. `cool_stuff`, $p < .001$; `telephony` vs. `cool_stuff` = 1.16 days, $p < .001$).
* **Effect Size:** Product category explains only **0.14%** of the variance in delay days (partial $\eta^2 = 0.0014$), and the largest pairwise difference is very small (Hedges' $g = 0.11$; every one of the 66 pairs is below $|g| = 0.12$, against a conventional "small" threshold of 0.2).
* **Operational Takeaway:** Category-level differences in shipping delay have **small practical effect size** compared to the **Day-4 Review Cliff** (+33.4 pp surge in 1-star reviews). Operational interventions should therefore prioritize **delay-threshold alerts (Day 2)** and **multi-item fulfillment audits** rather than category-specific carrier rules.

---

## 4. Key Model Takeaways & Business Implications

1. **Fulfillment Friction vs. Logistics Delay (`Multi-Item Order`, OR = 3.05, 95% CI [2.86, 3.25]):**
   Controlling for delivery duration, multi-item orders still more than **triple** the odds of a 1-star review (+205.1%). Combined with its near-zero correlation with `Days Late` ($\rho = -0.020$), this confirms that multi-item dissatisfaction stems from **packaging defects, missing/wrong items, or split-shipment friction** rather than slower transit.
2. **Compounding Daily Delay Penalty (`Delay Duration (+1 Day)`, OR = 1.18, 95% CI [1.16, 1.19]):**
   Every additional day past the estimated delivery date increases 1-star review odds by **17.8%** (compounding exponentially across multi-day delays), aligning with the **Day-4 Review Cliff** observed in the Tableau Executive Overview.
3. **Structural Regional Risk in Rio de Janeiro (`RJ State`, OR = 1.32, 95% CI [1.24, 1.40]):**
   Even after holding delivery delay and cross-state transit constant, orders delivered to **RJ** carry **+31.8%** higher odds of a 1-star review. This indicates non-delay last-mile issues (e.g., carrier handling quality, security/pickup-point friction) unique to the RJ market.
4. **Suppression Effect Resolved (`Order Value` OR = 1.18; `Freight Ratio` OR = 1.04; Interaction OR = 1.01):**
   Higher-value orders carry stricter customer expectations (+18.2% odds per unit increase in `Log GMV`). Once `Log GMV` is controlled for, `Freight Ratio` (+10 pp) emerges as a statistically significant risk factor (+4.2% odds), and the positive `Delay × Freight Ratio` interaction ($\text{OR} = 1.0088$, $95\%$ CI $[1.0038, 1.0137]$) shows that customers who pay high relative shipping fees penalize delivery delays even more harshly.

---

## 5. Reproducibility & Artifacts

* **Consolidated Jamovi Output Report (PDF):** [`./jamovi_output_report.pdf`](./jamovi_output_report.pdf) *(Logistic Regression, 7×7 Spearman Matrix, Welch's ANOVA & 12-Category Games-Howell Post-Hoc)*
* **Regression Summary CSV:** [`../data/olist_logit_or.csv`](../data/olist_logit_or.csv)
* **Spearman Matrix CSV:** [`../data/olist_spearman_corr_heatmap.csv`](../data/olist_spearman_corr_heatmap.csv)
* **Python Replication Notebook:** [`../notebooks/python_replication.ipynb`](../notebooks/python_replication.ipynb) *(re-runs all three analyses and checks every correlation and odds ratio against the jamovi output; also reports model fit and effect sizes)*