# Olist E-Commerce Performance & 1-Star Review Drivers Analysis

An end-to-end data analytics case study investigating the root causes of 1-star customer reviews and GMV leverage across **95,824 delivered orders** from the Brazilian E-Commerce Public Dataset by Olist.

🔗 **Interactive Dashboard:** [View on Tableau Public](https://public.tableau.com/app/profile/chejui.chang/viz/e-commerence_analysis/ExecutiveOverview)

![Executive Overview Preview](images/executive_overview.png)

---

## 🎯 Business Problem
High 1-star review rates directly erode marketplace trust and repeat purchase intent. While logistics delays are often blamed as the sole culprit, this project uses **multivariate statistical modeling** to separate operational bottlenecks, fulfillment defects, and payment economics—identifying actionable intervention windows for Operations and Product teams.

---

## 🛠️ Tech Stack & Pipeline
* **Data Engineering:** Google BigQuery SQL (`vw_olist_order_mart`, cleaning & feature engineering on $N = 95,824$ delivered orders)
* **Statistical Modeling:** Jamovi (Spearman's Rank Correlation Matrix, Welch's ANOVA & Binomial Logistic Regression with 95% CI)
* **BI & Visualization:** Tableau Public (1440×900 2-page interactive dashboard with dynamic parameter view-switching & cross-filtering)

---

## 📊 Key Findings & Business Recommendations

### 1. The "Day-4 Review Cliff" & Golden Recovery Window
* **Finding:** Delivery delay is the strongest univariate driver of 1-star reviews ($\rho = 0.401, p < .001$). Orders delayed **1–3 days** maintain a **26.3%** 1-star rate (*Golden Recovery Window*), but once delays hit **4–7 days**, the 1-star rate surges by **+33.1 percentage points** to **59.3%**.
* **Action:** Deploy automated proactive customer outreach (e.g., delay alerts + shipping vouchers) at **Day 2 of delay** to intercept dissatisfied buyers before they cross the Day-4 threshold.

### 2. Multi-Item Order Risk is Independent of Logistics Delay
* **Finding:** While multi-item orders show virtually zero correlation with delivery delay ($\rho = -0.020$), multivariate logistic regression reveals they carry **3.05× higher odds** of receiving a 1-star review.
* **Action:** Audit seller fulfillment workflows, packaging quality, and split-shipment communication for multi-item carts rather than focusing solely on carrier speed.

### 3. Suppression Effect Uncovered via Multivariate Modeling
* **Finding:** Univariate analysis makes Freight Ratio appear unrelated to 1-star reviews ($\rho = 0.009$), masked by its strong negative correlation with Order Value ($\text{Log GMV}, \rho = -0.706$). Binomial Logistic Regression isolates these confounding effects to quantify true risk drivers.

### 4. Regional Outlier & Installment GMV Engine
* **Regional Risk:** Rio de Janeiro (**RJ**) stands out as a high-volume, high-risk outlier in both late delivery rate and 1-star review rate (viewable via dynamic Scatter Plot / Brazil Choropleth Map toggle).
* **Payment Economics:** The **7–10× credit card installment tier** acts as the core GMV engine—driving **31.5% of total GMV** from just **15.7% of orders** (**3.31× AOV**). Protecting delivery SLAs for high-installment orders yields the highest revenue retention ROI.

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
├── data/
│   ├── olist_logit_or.csv
│   └── olist_spearman_corr_heatmap.csv
├── tableau/
│   └── olist_ecommerce_analysis.twbx
└── images/
    ├── executive_overview.png
    └── statistical_appendix.png
```
