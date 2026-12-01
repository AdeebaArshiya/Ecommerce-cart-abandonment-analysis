# E-Commerce Cart Abandonment & Conversion Funnel Analysis

![Power BI Dashboard Preview](dashboard_preview.png)

## Executive Summary
An end-to-end conversion funnel and cart abandonment analysis of **3.53 million** clickstream events from an online cosmetics retailer (December 2019). Combining **Python (Pandas, SciPy)**, **SQL (DuckDB)**, and **Power BI**, this project diagnoses checkout drop-off drivers and quantifies revenue recovery opportunities.

* **Headline Problem:** **82.51%** of cart sessions are abandoned, leaving **$3.83M** in unpurchased carts against **$1.08M** in realized monthly revenue (a 3.5x gap).
* **Core Discovery:** Shoppers are multi-item basket builders (**63.08%** immediately add another item after carting), and converted carts have more than double the median value of abandoned carts (**$24.02 vs. $11.28**, *p* < 0.0001).
* **Business Impact:** Recovering just **5%** of abandoned cart value generates **~$191.7K/month** in incremental revenue.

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

## Business Recommendations (Revenue Recovery Plan)
1. **Launch a "$25 Free Shipping" Progress Bar in the Cart Drawer:** Directly bridges the statistically proven gap between abandoned (**$11.28**) and converted (**$24.02**) median baskets, offsetting checkout shipping shock on small cosmetic orders.
2. **Introduce Tiered Multi-Item Bundles ("Buy 3, Get 10% Off"):** Leverages the **82.26%** multi-item basket-building behavior found via SQL `LEAD()` analysis rather than pushing single-item "Buy Now" buttons.
3. **Deploy Automated 1-Hour Cart Recovery Triggers on Peak Days:** Prioritize automated email/push reminders for Mid-Range and Premium carts during high-abandonment December holiday windows (Dec 8–10 and Dec 15–17).

---

## How to Reproduce
1. Download the [eCommerce Events History in Cosmetics Shop](https://www.kaggle.com/datasets/mkechinov/ecommerce-events-history-in-cosmetics-shop) dataset from Kaggle and place `2019-Dec.csv` in a local `data/` folder.
2. Run the notebooks in order: `01_inspection_and_cleaning.ipynb` → `02_sql_funnel_analysis.ipynb` → `03_hypothesis_testing.ipynb`.
3. Open `cart_abandonment_dashboard.pbix` in Power BI Desktop and click **Refresh** to connect to the exported `fact_sessions.csv` and `post_cart_actions.csv` files.