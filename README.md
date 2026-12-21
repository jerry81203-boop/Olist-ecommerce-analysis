# Olist E-Commerce Performance & 1-Star Review Drivers Analysis

An end-to-end data analytics case study investigating the root causes of 1-star customer reviews and GMV leverage across **95,824 delivered and reviewed orders** from the Brazilian E-Commerce Public Dataset by Olist.

🔗 **Interactive Dashboard:** [View on Tableau Public](https://public.tableau.com/app/profile/chejui.chang/viz/e-commerence_analysis/ExecutiveOverview)

![Executive Overview Preview](images/executive_overview.png)

---

## 🎯 Business Problem
High 1-star review rates directly erode marketplace trust and repeat purchase intent. While logistics delays are often blamed as the sole culprit, this project uses **multivariate statistical modeling** to separate operational bottlenecks, fulfillment defects, and payment economics—identifying actionable intervention windows for Operations and Product teams.

---

## 📦 Data
* **Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle) — ~100k orders placed on Olist marketplaces in Brazil, 2016–2018.
* **License:** CC BY-NC-SA 4.0. Raw CSVs are not redistributed in this repository; only aggregated outputs (`data/`) are included.
* **Scope:** Delivered orders only; one row per order after de-duplicating item, payment and review fan-out (see `sql/01_data_profiling/02_fan_out_data_overview.sql` and `sql/03_analysis/12_fanout_check.sql`).
* **Sample:** 99,441 orders → 96,478 delivered → 96,470 with delivery dates → **95,824 with a review** (analysis sample used throughout; `sql/03_analysis/27_sample_funnel.sql`).

---

## 🛠️ Tech Stack & Pipeline
* **Data Engineering:** Google BigQuery SQL (`vw_olist_order_mart`, cleaning & feature engineering on $N = 95,824$ delivered orders)
* **Statistical Modeling:** Jamovi (Spearman's Rank Correlation Matrix, Welch's ANOVA & Binomial Logistic Regression with 95% CI)
* **Validation:** Python (pandas, scipy, statsmodels, pingouin) re-runs every jamovi analysis in [`notebooks/python_replication.ipynb`](notebooks/python_replication.ipynb); all correlations, odds ratios and confidence intervals match the jamovi output.
* **BI & Visualization:** Tableau Public (1440×900 2-page interactive dashboard with dynamic parameter view-switching & cross-filtering)

---

## 📊 Key Findings & Business Recommendations

### 1. The "Day-4 Review Cliff" & Golden Recovery Window
* **Finding:** Delivery delay is the strongest univariate driver of 1-star reviews ($\rho = 0.401, p < .001$). Orders delayed **1–3 days** maintain a **25.2%** 1-star rate (*Golden Recovery Window*), but once delays hit **4–7 days**, the 1-star rate jumps to **58.6%** — a **+33.4 percentage-point** surge (`sql/03_analysis/13_delivery_day_and_review.sql`).
* **Action:** Deploy automated proactive customer outreach (e.g., delay alerts + shipping vouchers) at **Day 2 of delay** to intercept dissatisfied buyers before they cross the Day-4 threshold.
* **Scale check:** The cliff is steep but narrow. Late orders are only **6.7%** of orders yet account for **36.6%** of all 1-star reviews, while orders delivered on or before the estimated date still generate the majority (**63.4%**) of 1-star reviews because they make up 93.3% of volume. A Day-2 alert would reach the **5.8%** of orders that end up 2+ days late, which hold about **35%** of all 1-star reviews; the rest call for non-delay levers (see Finding 2).

  | Delivery vs. estimated date | % of orders | 1-star rate | % of all 1-star reviews |
  | :--- | ---: | ---: | ---: |
  | On or before estimate | 93.3% | 6.6% | 63.4% |
  | 1–3 days late | 1.9% | 25.2% | 5.0% |
  | 4–7 days late | 1.8% | 58.6% | 10.9% |
  | 8+ days late | 2.9% | 69.9% | 20.7% |

  *Sample: 95,824 delivered and reviewed orders (`sql/03_analysis/23_one_star_share_by_delay.sql`). Olist's estimated delivery dates are typically generous, so "on or before estimate" does not necessarily mean fast delivery.*

### 2. Multi-Item Order Risk is Independent of Logistics Delay
* **Finding:** While multi-item orders show virtually zero correlation with delivery delay ($\rho = -0.020$), multivariate logistic regression reveals they carry **3.05× higher odds** of receiving a 1-star review.
* **Action:** Audit seller fulfillment workflows, packaging quality, and split-shipment communication for multi-item carts rather than focusing solely on carrier speed.

### 3. Suppression Effect Uncovered via Multivariate Modeling
* **Finding:** Univariate analysis makes Freight Ratio appear unrelated to 1-star reviews ($\rho = 0.009$), masked by its strong negative correlation with Order Value ($\text{Log GMV}, \rho = -0.706$). Binomial Logistic Regression isolates these confounding effects to quantify true risk drivers.

### 4. Regional Outlier & Installment GMV Engine
* **Regional Risk:** Rio de Janeiro (**RJ**) stands out as a high-volume, high-risk outlier in both late delivery rate and 1-star review rate (viewable via dynamic Scatter Plot / Brazil Choropleth Map toggle).
* **Payment Economics:** Among credit-card orders, the **7–10× installment tier** acts as the core GMV engine—driving **31.5% of credit-card GMV** from just **15.7% of credit-card orders**, with an average order value **3.31× that of single-payment (1×) orders**. Protecting delivery SLAs for high-installment orders yields the highest revenue retention ROI.

---

## 📈 Statistical Appendix
Spearman correlation matrix and methodology notes (page 2 of the dashboard). Full model outputs are in [`analysis/analysis_methodology_report.md`](analysis/analysis_methodology_report.md) and [`analysis/jamovi_output_report.pdf`](analysis/jamovi_output_report.pdf).

![Statistical Appendix Preview](images/statistical_appendix.png)

---

## 🔁 How to Reproduce
1. Download the CSVs from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and load them into a BigQuery dataset named `Olist_data` with these table names: `order_data`, `customers_dataset`, `order_items_data`, `order_payments_data`, `order_review_data`, `products_data`, `sellers_data`, `category_name_translation` (the translation table was loaded without a header row, so its columns are `string_field_0` / `string_field_1`).
2. Run the SQL files in numeric order: `01_data_profiling/` → `02_staging_views/` (creates the views) → `03_analysis/`.
3. Export `17_category_delay_anova.sql` and `18_for_regression.sql` results to CSV and open the `.omv` files in [jamovi](https://www.jamovi.org/) to reproduce the ANOVA and logistic regression. Alternatively, save the two CSVs in the project root as `category_delay.csv` and `for_regression.csv` and run `notebooks/python_replication.ipynb`.
4. `22_order_level_tableau_extract.sql` is the data source for `tableau/Olist_e-commerce_analysis.twbx`.

---

## 📁 Repository Structure
```text
olist-ecommerce-analysis/
├── README.md
├── sql/
│   ├── 01_data_profiling/
│   ├── 02_staging_views/
│   └── 03_analysis/
├── analysis/
│   ├── analysis_methodology_report.md
│   ├── jamovi_output_report.pdf
│   ├── 01_spearman_correlation.omv
│   ├── 02_logistic_regression.omv
│   └── 03_category_delay_anova.omv
├── notebooks/
│   └── python_replication.ipynb
├── data/
│   ├── olist_logit_or.csv
│   └── olist_spearman_corr_heatmap.csv
├── tableau/
│   └── Olist_e-commerce_analysis.twbx
└── images/
    ├── executive_overview.png
    └── statistical_appendix.png
```

---

## 👤 Author
**Jerry** — Data Analyst

[GitHub](https://github.com/jerry81203-boop) · [Tableau Public](https://public.tableau.com/app/profile/chejui.chang)
