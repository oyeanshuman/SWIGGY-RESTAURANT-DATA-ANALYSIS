# SWIGGY-RESTAURANT-DATA-ANALYSIS
End-to-end Swiggy Restaurant Data Analysis using Python, Pandas, NumPy, MySQL and Power BI. Includes data cleaning, EDA, SQL business analysis, KPI development and an interactive 3-page dashboard covering ratings, cuisines, pricing, offers and location insights.
# Swiggy Restaurant Data Analysis | End-to-End Data Analytics Project

![Python](https://img.shields.io/badge/Python-3.x-blue?logo=python)
![Pandas](https://img.shields.io/badge/Pandas-Data%20Analysis-150458?logo=pandas)
![MySQL](https://img.shields.io/badge/MySQL-SQL%20Analysis-4479A1?logo=mysql)
![Power%20BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi)

An end-to-end data analytics project exploring restaurant listings associated with Swiggy. The project uses **Python (Pandas and NumPy)** for data cleaning and exploratory analysis, **MySQL** for business-focused SQL analysis, and **Power BI** for an interactive three-page dashboard.

---

## Project Description

The objective of this project is to analyse restaurant ratings, customer-rating engagement, cuisine availability, pricing, promotional offers and location coverage using a large restaurant-listing dataset.

The workflow starts with raw CSV data profiling and preprocessing in Jupyter Notebook. The cleaned restaurant-level data and a separate cuisine-level dataset are then loaded into MySQL for structured querying. Finally, Power BI is used to build an interactive dashboard that presents key performance indicators (KPIs), comparisons and business insights.

The analysis is descriptive: it identifies patterns and relationships in the available listing data. It does not establish causal relationships or measure actual revenue impact because order-level, customer-level and transaction data are not included.

## Dataset

**Dataset name:** Swiggy Restaurants Dataset  
**Kaggle publisher:** rrkcoder  
**Dataset link:** [Swiggy Restaurants Dataset on Kaggle](https://www.kaggle.com/datasets/rrkcoder/swiggy-restaurants-dataset/data)

### Dataset size

| Stage | Records | Columns / coverage |
|---|---:|---|
| Original dataset | 140,657 | 10 source columns |
| Cleaned restaurant-level dataset | 139,321 | 581 distinct locations |
| Numeric ratings available | 105,864 | Remaining rating values are unavailable/status values |

The source is a restaurant-listing snapshot, not an order-level dataset. It does not contain customer identities, order transactions, actual sales, basket values or offer redemption data.

### Source dataset fields

| Field | Description |
|---|---|
| `Restaurant Name` | Restaurant/listing name |
| `Cuisine` | One or more cuisine labels stored as comma-separated text |
| `Rating` | Displayed restaurant rating; may contain values such as `--` or `NEW` |
| `Number of Ratings` | Displayed rating count, sometimes abbreviated (for example, `1K+`) |
| `Average Price` | Displayed average price for two, stored as formatted text |
| `Number of Offers` | Number of offers shown for the restaurant |
| `Offer Name` | Promotional offer text |
| `Area` | Local area/sub-location |
| `Pure Veg` | Vegetarian classification (`Yes` / `No`) |
| `Location` | City/location label |

## Technologies & Tools

| Tool / Library | Purpose |
|---|---|
| Python | Main programming language for data preparation and analysis |
| Jupyter Notebook | Interactive development and documentation of the analysis |
| Pandas | Data manipulation, cleaning, grouping, aggregation and reshaping |
| NumPy | Numeric operations and missing-value handling |
| Matplotlib | EDA charts and visualisations |
| Seaborn | Statistical visualisations and heatmaps |
| MySQL | Relational storage and SQL-based business analysis |
| SQLAlchemy | Python-to-MySQL database engine/connection layer |
| PyMySQL | MySQL driver used by SQLAlchemy to connect Python to MySQL |
| Power BI Desktop | Interactive dashboard development and visual analytics |
| Power BI MySQL connector | Connects Power BI to the MySQL database |

> **Connection note:** In the notebook, the Python-to-MySQL connection is created with SQLAlchemy using the `mysql+pymysql` dialect. Power BI connects to the MySQL database through its MySQL database connector. Connection credentials are intentionally not included in this repository.

## Repository Structure

The repository is organised as follows (adjust folder or file names to match the files uploaded):

```text
Swiggy-Restaurant-Analysis/
│
├── README.md
│
├── Notebooks/
│   └── Swiggy_restaurant_analysis.ipynb
│
├── SQL/
│   └── Swiggy_restaurant_analysis_final.sql
│
├── PowerBI/
│   ├── Swiggy_Restaurant_Analysis.pbix
│   └── Dashboard_Screenshots/
│       ├── Restaurant_Overview.png
│       ├── Ratings_Engagement.png
│       └── Cuisine_Pricing.png
│
└── Project_Report/
    ├── Swiggy_Restaurant_Analysis_Project_Report.docx
    └── Swiggy_Restaurant_Analysis_Project_Report.md
```

If you keep the files in the repository root instead of folders, update this tree to reflect the actual layout.

## Project Workflow & Methodology

### 1. Data Loading and Initial Inspection

The CSV file was loaded into Pandas:

```python
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

df = pd.read_csv("swiggy_file.csv")
```

Initial profiling included:

- Dataset dimensions using `shape`
- Column names and data types using `info()`
- Missing values using `isnull().sum()`
- Distinct values using `nunique()`
- Duplicate-record checks using `duplicated()`

### 2. Data Cleaning & Preprocessing

The original dataset contained **140,657 rows and 10 columns**. The following steps were performed:

1. **Duplicate removal:** Identified and removed 1,336 fully duplicated records, leaving 139,321 restaurant records.
2. **Rating cleaning:** Preserved the original rating status in a separate `Rating Status` field. The values `--` and `NEW` were treated as non-numeric statuses, and the numeric `Rating` field was converted using `pd.to_numeric()`. Missing ratings were retained as null rather than imputed.
3. **Rating-count cleaning:** Normalised abbreviated values such as `1K+` and `5K+`, removed plus annotations and non-numeric characters, and converted the field to numeric. These transformed values represent displayed thresholds/rounded counts, not necessarily exact review totals.
4. **Price cleaning:** Renamed `Average Price` to `Average Price for Two`, removed currency symbols and descriptive text, and converted the field to numeric.
5. **Price outlier investigation:** Used the IQR method to flag potential outliers, then manually inspected extreme observations. The value ₹199,246 for The Food Town (Lalitpur/Azadpura) was treated as anomalous and replaced with a missing value. Other high values were not removed automatically.
6. **Missing values:** Filled missing `Cuisine` with `Unknown`, missing `Offer Name` with `No Offers`, and missing `Area` with `Unknown`. Missing numeric ratings and rating counts were not fabricated.
7. **Unique identifier:** Added a sequential `restaurant_id` to uniquely identify each cleaned restaurant record.
8. **Feature engineering:** Created `Rating Engagement` and `Price Category` fields for segmented analysis.

### 3. Feature Engineering

#### Rating Engagement

The cleaned `Number of Ratings` field was grouped into engagement bands:

| Rating-count range | Engagement category |
|---:|---|
| 0–9 | Very Low |
| 10–49 | Low |
| 50–99 | Moderate |
| 100–499 | High |
| 500–999 | Very High |
| 1,000+ | Exceptional |

Because the original values can be abbreviated or threshold-based, these groups should be interpreted as **rating-count engagement bands**, not exact customer counts.

#### Price Category

`Average Price for Two` was divided into four analytical price segments:

| Price range | Category |
|---:|---|
| Up to ₹200 | Budget |
| ₹201–₹250 | Mid-Low |
| ₹251–₹300 | Mid-High |
| Above ₹300 | Premium |

The category boundaries are project-defined analytical segments, not official Swiggy price classifications.

### 4. Cuisine Data Transformation

The source `Cuisine` field can contain multiple cuisines in one comma-separated cell. To analyse individual cuisines independently:

1. Selected the restaurant ID, restaurant name, cuisine, rating, price category and rating engagement fields.
2. Split the comma-separated cuisine values.
3. Used Pandas `explode()` to create one row per restaurant–cuisine association.
4. Trimmed leading/trailing spaces.
5. Removed invalid promotional or non-cuisine strings, including entries such as `Free Delivery ! Limited Stocks!`, `Popular Brand Store`, `Rs.40 Off` and other promotional text.
6. Standardised inconsistent labels and capitalisation (for example, `chinese` → `Chinese`, `North indian` → `North Indian`, and `Burger` → `Burgers`).
7. Removed duplicate restaurant–cuisine combinations using `restaurant_id` and `Cuisine`.
8. Retained `Unknown` as a placeholder in the source-level data, but excluded it from cuisine rankings, cuisine-pair analysis and the Total Cuisines KPI.

The final Power BI cuisine KPI reports **112 cuisine categories excluding `Unknown`**.

### 5. Exploratory Data Analysis (EDA)

EDA was performed in Jupyter Notebook using Pandas, NumPy, Matplotlib and Seaborn.

#### Univariate analysis

- Rating distribution
- Number of ratings distribution, including a log-scale view
- Average price for two distribution
- Number of offers distribution
- Pure Veg vs non-Pure-Veg restaurant share
- Restaurant count by location
- Combined cuisine labels and individual cuisine frequencies

#### Bivariate analysis

- Average rating by rating-engagement category
- Average rating by price category
- Average rating by number of offers
- Average rating by Pure Veg status
- Average rating by location, with minimum restaurant-count conditions
- Average rating of individual cuisines, with minimum cuisine sample sizes

#### Multivariate analysis

- Average rating by price category and rating engagement
- Average rating by cuisine and price category
- Average rating by location and price category
- Average rating by cuisine and rating engagement

Heatmaps and grouped aggregations were used to compare segment-level averages. Minimum group-size conditions were applied in selected analyses to avoid over-interpreting very small groups.

## MySQL Database & Table Design

**Database name:** `Swiggy_restaurant_analysis`

The cleaned datasets were loaded from Jupyter Notebook into MySQL using Pandas `to_sql()` with the SQLAlchemy engine and PyMySQL driver.

### Important table naming convention

The table names differ between the Python notebook, MySQL and Power BI model:

| Platform | Table name | Purpose |
|---|---|---|
| MySQL | `dataset` | Main cleaned restaurant-level table |
| MySQL | `cuisine_data` | Exploded restaurant–cuisine table |
| MySQL | `cuisine_pairs` | Restaurant-level cuisine-pair table created by the SQL script |
| Power BI | `maindataset` | Main restaurant-level table used in the Power BI data model |

**Note:** The supplied SQL script creates the table named `cuisine_pairs` (plural). If your live MySQL table is named `cuisine_pair` (singular), make the SQL script and this documentation consistent before publishing. The main table is called `dataset` in MySQL and `maindataset` in Power BI.

### Table schemas

#### `dataset` — main restaurant-level table

The cleaned main table contains the restaurant-level attributes and engineered fields:

| Column | Description |
|---|---|
| `restaurant_id` | Unique restaurant identifier |
| `restaurant_name` | Restaurant name |
| `cuisine` | Original combined cuisine text |
| `rating` | Numeric restaurant rating; null where unavailable |
| `number_of_ratings` | Cleaned numeric representation of displayed rating count |
| `average_price_for_two` | Numeric average price for two |
| `number_of_offers` | Number of displayed offers |
| `offer_name` | Offer text or `No Offers` |
| `area` | Area/sub-location or `Unknown` |
| `pure_veg` | Vegetarian classification |
| `location` | Location label |
| `rating_status` | Original non-numeric rating status where applicable |
| `rating_engagement` | Derived rating-count engagement band |
| `price_category` | Derived price segment |

#### `cuisine_data` — exploded cuisine-level table

| Column | Description |
|---|---|
| `restaurant_id` | Links cuisine association to the main restaurant record |
| `restaurant_name` | Restaurant name |
| `cuisine` | One individual cuisine per row |
| `rating` | Restaurant rating carried to the cuisine association |
| `price_category` | Restaurant price segment |
| `rating_engagement` | Restaurant rating-count engagement band |

A restaurant can have multiple rows in `cuisine_data` because it can offer multiple cuisines. Therefore, use `COUNT(DISTINCT restaurant_id)` when the required metric is the number of unique restaurants.

#### `cuisine_pairs` — cuisine combinations

| Column | Description |
|---|---|
| `restaurant_id` | Restaurant identifier |
| `cuisine_pair` | Pair of cuisines offered by the same restaurant |

Cuisine pairs are generated using a self-join of `cuisine_data`, matching rows with the same `restaurant_id` and ordering the cuisine names to avoid reversed duplicate pairs. This represents cuisines listed together by a restaurant; it does **not** represent customers ordering those cuisines together.

### Python-to-MySQL connection

The notebook uses SQLAlchemy and PyMySQL. The connection pattern is:

```python
from sqlalchemy import create_engine

username = "YOUR_MYSQL_USERNAME"
password = "YOUR_MYSQL_PASSWORD"
host = "localhost"
port = "3306"
database = "Swiggy_restaurant_analysis"

engine = create_engine(
    f"mysql+pymysql://{username}:{password}@{host}:{port}/{database}"
)
```

The tables are exported from Pandas using `to_sql()`:

```python
df_sql.to_sql(
    name="dataset",
    con=engine,
    if_exists="replace",
    index=False
)

cuisine_data.to_sql(
    name="cuisine_data",
    con=engine,
    if_exists="replace",
    index=False
)
```

Do not commit real usernames, passwords, tokens or connection strings to GitHub. Use environment variables or a local configuration file excluded through `.gitignore`.

### SQL Analysis

The SQL script contains business questions grouped into the following themes:

**Restaurant performance & customer engagement**
- Highly rated restaurants with meaningful rating engagement
- Highly rated restaurants with affordable prices
- High-engagement restaurants with below-average ratings

**Cuisine & location analysis**
- Highest-rated individual cuisines with minimum sample sizes
- Locations with strong average ratings and substantial restaurant presence
- Rating differences across location and price category
- Highly rated cuisines with relatively limited restaurant presence
- Most common cuisine combinations

**Offers & promotional analysis**
- Percentage of restaurants without offers
- Highly rated restaurants with the maximum number of offers
- Highly rated restaurants with few or no offers

**Advanced SQL**
- CTEs to calculate location-level statistics
- Self-joins to identify cuisine pairs
- Window functions (`ROW_NUMBER()`) to identify the top cuisine within each price category
- Conditional aggregation with `CASE WHEN` for KPI calculations
- `COUNT(DISTINCT ...)`, `GROUP BY`, `HAVING`, subqueries and sorting

## Power BI Dashboard

The Power BI report contains three pages with a consistent Swiggy-inspired orange theme, KPI cards, interactive slicers, visual interactions and page-specific reset buttons/bookmarks.

### Page 1 — Restaurant Overview

Focus: overall restaurant-listing landscape.

- Headline restaurant KPIs
- Restaurant distribution by location using a map visual
- Top 10 locations by restaurant count
- Pure Veg vs non-Pure-Veg restaurant distribution
- Restaurant coverage and overview comparisons

### Page 2 — Ratings & Engagement

Focus: restaurant rating patterns and rating-count engagement.

- Rating distribution
- Highly rated restaurant percentage
- Rating engagement comparisons
- Average ratings across price categories
- Rating comparisons by vegetarian status
- Average rating by location

**Sample-size filter:** The `Average Rating by Location` visual uses a visual-level filter of at least **30 rated restaurants**. This threshold applies only to that chart, not to the other visuals or KPI cards on the page.

### Page 3 — Cuisine & Pricing

Focus: cuisine availability, cuisine combinations and price patterns.

- Total cuisine categories (excluding `Unknown`)
- Most common cuisine
- Top cuisines by restaurant count
- Average price for two by cuisine
- Top cuisine combinations
- Average rating across top cuisines
- Cuisine distribution across price categories

### Power BI model naming

The main restaurant-level table is named **`maindataset`** in Power BI. This is the Power BI model name; it corresponds to the main cleaned restaurant table called **`dataset`** in MySQL.

## Key Performance Indicators (KPIs)

The project analyses and/or displays the following indicators:

| KPI | Definition |
|---|---|
| Total Restaurants | Distinct count of `restaurant_id` in the main dataset |
| Average Rating | Mean of available numeric restaurant ratings |
| Average Price for Two | Mean of valid cleaned price values |
| Highly Rated Restaurants (%) | Share of rated restaurants with rating ≥ 4.0 |
| Pure Veg Restaurants (%) | Share of restaurants with `pure_veg = Yes` |
| Restaurants Without Offers (%) | Share of records with `number_of_offers = 0` |
| Total Cuisines | Distinct cuisine count excluding `Unknown` |
| Most Common Cuisine | Cuisine with the largest number of restaurant associations |
| Estimated Rating Engagement | Sum/aggregation of cleaned displayed rating-count values; approximate because source values may be rounded or thresholded |

## Key Insights & Findings

The following findings are based on the cleaned analysis results and documented project outputs:

1. **Dataset coverage:** The cleaned main dataset contains **139,321 restaurant records** across **581 locations**.
2. **Ratings:** There are **105,864 numeric ratings**. The mean rating is approximately **4.04**, and the median is **4.1**.
3. **Highly rated listings:** **66.28%** of rated restaurants have a rating of at least 4.0.
4. **Low-rated listings:** **3.66%** of rated restaurants have a rating below 3.0.
5. **Price:** The median average price for two is **₹250**; the final mean is approximately **₹268.91** after the investigated anomalous price was excluded.
6. **Price and ratings:** Premium listings have the highest average rating among the four price categories (approximately **4.11**); the other three category averages are close to **4.02**.
7. **Rating engagement:** Average rating increases descriptively from approximately **3.91** in the Very Low engagement group to **4.19** in the Exceptional group.
8. **Vegetarian status:** Pure Veg listings have a slightly higher average rating (approximately **4.057**) than listings classified No (approximately **4.025**); the difference is small.
9. **Offers:** Average ratings do not show a clear increasing pattern as the number of offers increases.
10. **Cuisine:** The final dashboard counts **112 cuisine categories**, excluding `Unknown`.

These are descriptive patterns, not evidence that price, offers, cuisine or rating volume causes a particular rating outcome.

## Data Quality Investigation: Location Counts

An additional investigation examined whether some locations might have a collection limit near 2,000 listings.

- The cleaned dataset has 139,321 rows and 139,321 unique `restaurant_id` values.
- No duplicate restaurant IDs were found.
- All 581 location groups have contiguous ID ranges.
- Several locations have counts close to 2,000; Kanpur has 2,000 listings, while several others have 1,998.
- This supports the observation that IDs were assigned in location-wise blocks and raises a possible collection-limit question.

**Important limitation:** The available dataset and ID pattern do not prove that the source extraction was capped at 2,000 records per location. The report treats this as an unconfirmed data-coverage concern, not a confirmed scraping limit.

## Limitations

- The dataset is a listing snapshot and may not represent the complete restaurant universe on Swiggy.
- Rating-count values may be rounded or threshold-based (for example, `1K+`), so they are not exact review totals.
- 33,457 records do not have a numeric rating after cleaning.
- No order-level, customer-level, revenue, delivery-time or offer-redemption data is available.
- Observational relationships do not establish causality.
- The ₹199,246 price value was treated as anomalous; other unusual values may remain.
- Location labels may be ambiguous for map geocoding.
- The possible ~2,000-location collection ceiling is unconfirmed.
- `cuisine_data` has a restaurant–cuisine grain, so restaurant counts must use distinct restaurant IDs where appropriate.

## Future Scope

- Validate location coverage against the original collection methodology or independent listing sources.
- Add state, latitude and longitude fields for more accurate geographic analysis.
- Integrate order, revenue, delivery and customer feedback datasets.
- Track restaurant listings, ratings and offers over time.
- Use multivariate analysis to control for cuisine, location and price when studying rating differences.
- Analyse offer type, discount depth and redemption instead of offer count alone.
- Extend cuisine-pair analysis with association metrics while keeping menu co-listing separate from actual customer purchase behaviour.
- Automate data-quality checks and refresh the Power BI dashboard as new data becomes available.

## How to Reproduce the Project

1. Download the source CSV from the [Kaggle dataset page](https://www.kaggle.com/datasets/rrkcoder/swiggy-restaurants-dataset/data).
2. Place the CSV in the location expected by the notebook, or update the `pd.read_csv()` path. The notebook currently reads `swiggy_file.csv`.
3. Install the Python dependencies:

   ```bash
   pip install pandas numpy matplotlib seaborn sqlalchemy pymysql jupyter
   ```

4. Open and run the Jupyter Notebook from top to bottom.
5. Configure your local MySQL connection using your own credentials. Do not place credentials in a public notebook.
6. Create/use the database `Swiggy_restaurant_analysis` and export the cleaned main and cuisine tables from the notebook.
7. Run the SQL script in MySQL Workbench after confirming the expected table names and schema.
8. Open the Power BI `.pbix` file and configure the MySQL connection for your local environment if prompted. The main table in the Power BI model is named `maindataset`.

### Before running

- The notebook expects a local CSV file named `swiggy_file.csv` unless its path is changed.
- The SQL script expects MySQL tables named `dataset` and `cuisine_data`; it also creates `cuisine_pairs`.
- Power BI uses `maindataset` as the main model table. If you import or connect to a MySQL table named `dataset`, rename it in Power Query/model view or update the report's table references accordingly.
- Update local connection settings without committing secrets.

## Project Files

| File | Description |
|---|---|
| `Swiggy_restaurant_analysis.ipynb` | Python notebook for data profiling, cleaning, feature engineering and EDA |
| `Swiggy_restaurant_analysis_final.sql` | MySQL queries for restaurant, cuisine, location, offer and KPI analysis |
| `Swiggy_Restaurant_Analysis.pbix` | Power BI report file (include this in the repository if you intend to share it) |
| `Swiggy_Restaurant_Analysis_Project_Report.docx` | Full project report in Word format |
| `Swiggy_Restaurant_Analysis_Project_Report.md` | Markdown version of the detailed project report |
| `Dashboard_Screenshots/` | Images of the three Power BI dashboard pages |

## Author

**Anshuman Chandra**  
Data Analytics Portfolio Project

---

If you find this project useful, feel free to explore the notebook, SQL queries and dashboard files. Feedback and suggestions are welcome.
