# E-Commerce Cart Abandonment & Conversion Funnel Analysis

![Power BI Dashboard Preview](dashboard_preview.png)

## Overview
This project analyzes 3.53 million clickstream events from an online cosmetics store (December 2019) to find out why shoppers abandon their carts and where the store can recover lost revenue. I cleaned the raw logs in Python (Pandas), ran session and behavioral funnel queries in SQL (DuckDB), checked statistical significance with SciPy, and built an interactive dashboard in Power BI.

* 82.51% of cart sessions ended without a purchase, leaving $3.83M in abandoned carts compared to $1.08M in completed sales.
* Most shoppers build multi-item baskets rather than buying right away (63.08% add another product immediately after their first cart event).
* Completed orders have more than double the median cart value of abandoned ones ($24.02 vs. $11.28, p < 0.0001).
* Recovering even 5% of abandoned cart value adds roughly $191.7K in monthly revenue.

---

## Tech Stack & Project Architecture
* **Data Cleaning & Statistical Validation:** Python (`pandas`, `scipy.stats`), Jupyter Notebook
* **Funnel & Behavioral SQL:** Standard ANSI SQL executed via DuckDB (`CTEs`, `CASE WHEN`, `LEAD()` window functions)
* **BI & Data Modeling:** Power BI Desktop (session-grain fact table, decoupled event summary table, `SWITCH` funnel helper table, custom DAX measures)

```text
Cart_abandonment_analysis/
├── notebooks/
│   ├── 01_inspection_and_cleaning.ipynb   # Data audit, deduplication, null handling & export
│   ├── 02_sql_funnel_analysis.ipynb       # Executes SQL scripts via DuckDB on 3.34M rows
│   └── 03_hypothesis_testing.ipynb        # Mann-Whitney U test & Power BI table exports
├── sql/
│   ├── 01_funnel_analysis.sql             # Session-level funnel & abandoned cart value
│   ├── 02_next_action_tracking.sql        # Post-cart behavior using LEAD() window function
│   └── 03_price_tier_segmentation.sql     # Item-level abandonment & revenue by price bracket
├── cart_abandonment_dashboard.pbix        # Interactive Power BI report
├── dashboard_preview.png                  # Executive dashboard snapshot
└── .gitignore                             # Excludes large raw/processed CSVs (>100 MB)
```

---

## Methodology & Key Findings

### 1. Data Quality Audit (Python)
Audited **3,533,286** raw December 2019 events from the Kaggle REES46 Cosmetics Shop dataset before analysis:
* Removed **183,860 exact duplicate rows (~5.2%)** to prevent inflated cart counts and overstated revenue at risk.
* Filtered out **7,607 rows with `price <= 0`** (free samples/logging errors) and **~700 rows missing `user_session`**.
* Standardized `event_time` to datetime and imputed missing `brand` (42.74%) and `category_code` (98.35%) labels, yielding **3,341,175 clean rows** with zero nulls.

### 2. Funnel & Behavioral Diagnostics (SQL)
| Funnel Metric (Dec 2019) | Result |
| :--- | :---: |
| Total Sessions | 836,578 |
| View Sessions → Cart Sessions | 791,162 → 165,156 (**20.88%**) |
| Cart Sessions → Purchase Sessions | 165,156 → 28,894 (**17.49%**) |
| **Cart Abandonment Rate** | **82.51%** |
| Realized Revenue | **$1,077,689.23** |
| **Abandoned Cart Value** | **$3,833,927.50** |

* **Multi-Item Basket Behavior (`LEAD()`):** **63.08%** of cart additions are immediately followed by another `cart` event and **19.18%** return to `view` another product, while only **1.28%** proceed straight to `purchase`. Meanwhile, **16.47%** experience immediate friction (**8.68%** exit the session; **7.79%** remove the item).
* **Price-Tier Segmentation:** At the individual SKU level, abandonment is flat across all price tiers (**84.66%–86.60%**), proving high ticket prices are not the sole culprit. **Mid-Range ($5–$15)** and **Budget (<$5)** items hold **$2.55M (~69%)** of item-level abandoned value.

### 3. Statistical Validation (SciPy)
Tested whether session cart value significantly differs between abandoned and converted carts using a two-sided **Mann-Whitney U test** (chosen over a t-test due to heavily right-skewed cart distributions):
* **Abandoned Carts** (*n* = 141,559): Median = **$11.28** | Mean = $27.08
* **Converted Carts** (*n* = 23,597): Median = **$24.02** | Mean = $41.76
* **Test Result:** *U* = 1,127,099,032, ***p* < 0.0001** — statistically confirms that small-ticket baskets drop off at significantly higher rates than larger baskets.

---

## Recommendations
1. **Add a "$25 Free Shipping" progress bar in the cart drawer:** Converted carts sit around a $24 median while abandoned carts sit near $11. A clear $25 threshold nudges small-basket shoppers to add one more item instead of leaving when they see shipping costs.
2. **Offer multi-item bundles (e.g., "Buy 3, Get 10% Off"):** Since over 82% of cart actions lead to adding or viewing more products, bundle discounts fit how people actually shop here better than single-item pop-ups.
3. **Send 1-hour cart reminders on peak days:** Focus automated email or push reminders on Mid-Range and Premium carts during heavy December shopping spikes (Dec 8–10 and Dec 15–17).

---

## How to Reproduce
1. Download the [eCommerce Events History in Cosmetics Shop](https://www.kaggle.com/datasets/mkechinov/ecommerce-events-history-in-cosmetics-shop) dataset from Kaggle and place `2019-Dec.csv` in a local `data/` folder.
2. Run the notebooks in order: `01_inspection_and_cleaning.ipynb` → `02_sql_funnel_analysis.ipynb` → `03_hypothesis_testing.ipynb`.
3. Open `cart_abandonment_dashboard.pbix` in Power BI Desktop and click **Refresh** to connect to the exported `fact_sessions.csv` and `post_cart_actions.csv` files.
