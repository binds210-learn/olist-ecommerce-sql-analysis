# Olist: Brazilian E-Commerce Analysis

*Improving customer ratings through delivery, regions and product categories (2016–2018)*

*Ironhack Data Analytics Capstone · Track B (Business Analytics) · SQL & relational database*

## 1. Project Overview

Olist is a Brazilian e-commerce company that connects small sellers to large online marketplaces. After each purchase, the customer rates the experience from 1 to 5 stars.

Two numbers from the data show why ratings matter:

- **15% of all reviews are 1 or 2 stars** (14,575 of 99,224).
- **97% of customers order only once** (93,099 of 96,096 unique customers).

A bad experience is very likely the end of the customer relationship, so low ratings cost Olist future revenue.

**Business problem:** Olist wants better ratings and more loyal customers, but it needs to know **what causes low ratings** and **where to act first** with limited resources.

**Main question:** *How can Olist grow revenue and customer loyalty by fixing what causes low ratings?*

**Objectives:**

- Measure how delivery delays change the review score.
- Find out why customers give 1–2 star reviews.
- Identify the regions, states, product categories and sellers where problems are concentrated.
- Give Olist concrete, evidence-based recommendations.

**How data helps:** by linking orders, deliveries, reviews, products, sellers and locations in one relational database, SQL can show where broken delivery promises happen and how much they cost in ratings.

**GitHub Repository:** [binds210-learn/olist-ecommerce-sql-analysis](https://github.com/binds210-learn/olist-ecommerce-sql-analysis)

**Final Presentation:** [Olist presentation (Google Slides)](https://docs.google.com/presentation/d/1FhyVKHX0QrZRbXPGdO1Cc6YE8cuR3jEAUiLSZip5S7A/edit)

**Tableau Dashboard:** [Olist Project on Tableau Public](https://public.tableau.com/app/profile/bindu.valmiki/viz/Olist_Q4_Dashboard/Olist_project)

## 2. Research Questions

1. **Delivery:** Does late delivery lead to low ratings? How many orders arrive after the estimated date, by how many days, and how does the average review score change for early, on-time and late orders? Why do customers give 1–2 star reviews?
2. **Geography:** Which regions and states have the biggest delivery problems? How do delivery time, late-delivery rate and average rating differ across Brazil?
3. **Product categories:** Which categories bring the most revenue, and which high-revenue categories have below-average ratings?
4. **Severe delays (follow-up):** Where do orders that arrive **8 or more days late** concentrate: customer states, product categories and seller cities?

**Key definitions:**

| Term | Definition |
| --- | --- |
| Late order | Delivered **after** the estimated delivery date (order\_delivered\_customer\_date > order\_estimated\_delivery\_date) |
| Delivery delay | DATEDIFF(delivered date, estimated date) in days. Negative = early, 0 = on time, positive = late |
| Delivery time | DATEDIFF(delivered date, purchase date) in days |
| Severe delay | 8 or more days after the estimated date (the point where ratings fall below 2 stars) |
| Product revenue | SUM(order\_items.price) for all orders except canceled and unavailable. Freight is a shipping charge and is not counted as category revenue. All values are in Brazilian reais (R$) |
| Low rating | Review score of 1 or 2 |

## 3. Dataset Description

### Sources

| Source | Description | Licence |
| --- | --- | --- |
| [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle) | Real, anonymised data of about 100,000 orders made at Olist between **September 2016 and October 2018**, in 9 CSV files | CC BY-NC-SA 4.0 |
| [IBGE Localidades API](https://servicodados.ibge.gov.br/api/v1/localidades/estados) | Brazil's 27 states (26 states + Distrito Federal) with their names and regions, from the Brazilian Institute of Geography and Statistics | Public API, no key needed |

### Raw files

| File | Rows | Content | Used |
| --- | --- | --- | --- |
| olist\_orders\_dataset.csv | 99,441 | Order status, purchase, approval, carrier, delivery and estimated delivery dates | ✅ |
| olist\_order\_items\_dataset.csv | 112,650 | One row per item in an order: product, seller, price, freight | ✅ |
| olist\_order\_payments\_dataset.csv | 103,886 | Payment type, instalments and value (an order can be paid in several parts) | ✅ |
| olist\_order\_reviews\_dataset.csv | 99,224 | Review score (1–5), comment title and message (Portuguese), dates | ✅ |
| olist\_customers\_dataset.csv | 99,441 | Customer ID per order, unique customer ID, zip code prefix, city, state | ✅ |
| olist\_sellers\_dataset.csv | 3,095 | Seller zip code prefix, city, state | ✅ |
| olist\_products\_dataset.csv | 32,951 | Category (Portuguese), name and description length, photos, weight, size | ✅ |
| product\_category\_name\_translation.csv | 71 | Portuguese → English category names | ✅ |
| olist\_geolocation\_dataset.csv | 1,000,163 | Zip code prefix → latitude and longitude | ❌ Not used (see section 4) |
| IBGE API → state.csv | 27 | State code, state name, region | ✅ |

### How to get the raw data

The raw data can be downloaded from Kaggle: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

The state and region data comes from the [IBGE Localidades API](https://servicodados.ibge.gov.br/api/v1/localidades/estados).

The **cleaned tables** are included in data/clean/, so the SQL analysis can be reproduced without downloading the raw data.

### Relationships

The order is the centre of the data model:

- A **customer** places **orders** (customer\_id).
- An **order** contains **order items** (order\_id), each linked to a **product** (product\_id) and a **seller** (seller\_id).
- An **order** has **payments** and **reviews** (order\_id).
- A **product** belongs to a **category**, translated in **translation** (product\_category\_name).
- **Customers** and **sellers** are located in a **state** (state\_code), which belongs to a region.

All relationships are **one-to-many**: one order can have many order items, and one product can appear in many order items.

## 4. Data Quality Issues and Cleaning

All cleaning is in notebooks/Data\_clean.ipynb. Raw files were never overwritten; cleaned tables are saved in data/clean/.

### Main data quality issues

| Issue | Table | Decision and reason |
| --- | --- | --- |
| Zip code prefixes lose their leading zeros when read as numbers (09790 → 9790) | customers, sellers | Loaded as **text** with dtype=str. All prefixes checked to have 5 characters. Zip codes are codes, not numbers |
| Same city written with and without accents (são paulo vs sao paulo) | geolocation, customers, sellers | Lowercase, spaces removed, accents removed (NFKD normalisation). Geolocation city spellings fell from 8,011 to 5,967. Customer cities (4,119) were already clean |
| 1,000,163 rows, 261,831 exact duplicates (26%), many coordinates per zip prefix, and impossible coordinates outside Brazil | geolocation | **Table not used.** The business questions only need state-level location, which is already in customers and sellers. Joining it directly would multiply rows |
| 3 payments with type not\_defined and value 0 | payments | Removed: no real payment |
| Orders paid in up to 29 parts | payments | Checked: all small voucher payments. Valid, kept |
| 3,345 repeated customer\_unique\_id | customers | Not duplicates: repeat customers. Kept |
| Same order\_id in several rows | order\_items | Expected: one row per item. Key = order\_id + order\_item\_id |
| 814 review\_id values linked to more than one order | reviews | One review copied to several orders of the same purchase. Kept; a surrogate key review\_key was added in MySQL, with a unique index on review\_id + order\_id |
| Comment title (87,656) and message (58,247) missing | reviews | Expected: many customers only give stars. Rows kept. A cleaned comment column message\_clean (lowercase, no accents, no punctuation) was added for keyword analysis; the original text is kept for reading and quoting |
| Dates stored as text | orders, order\_items, reviews | Converted to datetime |
| Missing approval (160), carrier (1,783) and customer delivery (2,965) dates | orders | Explained by order status (canceled, unavailable, shipped, still in progress). Not filled. 14 delivered orders without approval date kept. 8 delivered orders without a delivery date excluded from the delivery analysis → **96,470 delivered orders** analysed |
| 610 products without category, name, description and photo count | products | Category filled with "unknown", so their sales are not lost. Other missing values not filled (not used) |
| Misspelled columns (product\_name\_lenght, product\_description\_lenght) | products | Renamed to product\_name\_length, product\_description\_length; product\_weight\_g renamed to product\_weight\_gm |
| 3 categories without English name (unknown, pc\_gamer, portateis\_cozinha\_e\_preparadores\_de\_alimentos) | translation | Added manually (71 → 74 rows), so every product has an English category |

## 5. Methodology

### Workflow

Kaggle CSVs + IBGE API → Python cleaning → MySQL database (9 tables) → SQL views and queries → Tableau dashboard → Recommendations

### Exploratory Data Analysis (Python)

- Reusable function to check every table: preview, data types, shape, missing values and duplicates.
- Value counts and describe() for statuses, payment types, scores, prices, freight and dates.
- Purchase frequency per customer (repeat customers).
- **Word-frequency analysis** of 1–2 star comments to find the most common complaint words in Portuguese.

### External data (API)

- notebooks/API.ipynb calls the IBGE API with requests, flattens the nested JSON with pd.json\_normalize, keeps state\_code, state\_name, region and saves state.csv.
- Used to group results by Brazil's 5 regions (Norte, Nordeste, Sudeste, Sul, Centro-Oeste).

### Database design

- **ERM** (conceptual model): figures/olist\_erm.png
- **ERD** (tables, keys, types): figures/olist\_erd.png
- **SQL schema** (MySQL 8.x): sql\_scripts/Olist\_sql\_schema.sql

Design decisions:

- 9 tables, 9 foreign keys, all pointing from child to parent table.
- IDs as CHAR(32), zip codes as CHAR(5), state codes as CHAR(2), money as DECIMAL(10,2) (exact), comments as TEXT.
- NOT NULL only on columns with no missing values; delivery dates and comments are nullable.
- order\_items, payments and reviews use auto-increment surrogate keys plus **unique indexes** on their natural pairs (order\_id + order\_item\_id, order\_id + payment\_sequential, review\_id + order\_id), so duplicates cannot be loaded.

### Loading the data

- notebooks/load\_to\_mysql.ipynb reads the clean CSVs (zip codes as text, dates parsed) and loads them with **pandas to\_sql() + SQLAlchemy + PyMySQL** (if\_exists="append", so the schema is kept).
- Login details are read from a .env file (not in the repository).
- Tables are loaded in foreign-key order: state, translation → customers, sellers, products → orders → order\_items, payments, reviews.
- Row counts in MySQL were compared with the DataFrames after loading.

### Business SQL queries

| Sql script | Question | Main techniques |
| --- | --- | --- |
| q1\_delivery\_reviews.sql | Q1 delivery and ratings | View order\_delivery (delay, status, delay bands with DATEDIFF + CASE), window functions for percentages, view low\_rating\_reasons (keyword classification with LIKE on Portuguese words), joins with reviews |
| q2\_state\_region.sql | Q2 regions and states | Joins customers → order\_delivery → reviews → state, COUNT(DISTINCT), conditional averages for late %, HAVING (min. 100 orders) |
| q3\_category\_analysis.sql | Q3 categories | Three CTEs: revenue per category, distinct order–category pairs, rating per category. Revenue and ratings are calculated **separately** to avoid double counting from orders with several items or reviews |
| q4\_severe\_late\_orders.sql | Q4 severe delays | Uses the views of orders 8+ days late (created in q1\_delivery\_reviews.sql), joined to customers, state, order items, products, translation and sellers |

Query results were exported to data/results/ and visualised in Tableau Public.

## 6. Key Findings

### Q1: Late delivery leads to low ratings

| Delivery | Reviews | Average rating |
| --- | --- | --- |
| Early | 88,653 | ★ 4.29 |
| On time | 1,291 | ★ 4.03 |
| 1–3 days late | 1,856 | ★ 3.29 |
| 4–7 days late | 1,756 | ★ 2.10 |
| 8–14 days late | 1,452 | ★ 1.68 |
| 15+ days late | 1,345 | ★ 1.72 |

- About **7% of delivered orders arrive late**.
- Late orders average **★ 2.27**, compared with **★ 4.29** for early deliveries: about **2 stars lost**.
- Even 1–3 days late drops the rating to ★ 3.29. **After a week late, the rating falls below 2 stars** and stays there.
- **Why customers complain** (10,882 low-score reviews with a comment):

| Reason | Share | Example keywords |
| --- | --- | --- |
| Delivery issue | **54.9%** | atraso (delay), prazo (deadline), não recebi (didn't receive), ainda (still) |
| Product issue | 19.8% | quebrado (broken), defeito (defect), errado (wrong), falta (missing) |
| General complaint | 2.3% | péssimo (terrible), não recomendo (don't recommend) |
| Refund issue | 2.1% | devolução (return), reembolso (refund), cancelar (cancel) |
| Other (no keyword matched) | 20.8% | — |

### Q2: The Northeast and Rio de Janeiro miss delivery promises most often

| Region | Orders | Avg delivery days | Late % | Avg rating |
| --- | --- | --- | --- | --- |
| Nordeste (Northeast) | 8,975 | 19.9 | **12.5%** | **★ 3.97** |
| Norte (North) | 1,779 | **22.5** | 8.3% | ★ 4.03 |
| Centro-Oeste (Central-West) | 5,594 | 14.9 | 6.4% | ★ 4.13 |
| Sudeste (Southeast) | 65,731 | 10.7 | 6.0% | ★ 4.18 |
| Sul (South) | 13,745 | 14.0 | 5.8% | ★ 4.19 |

- The **Northeast** has the most late deliveries (about twice the South) and the lowest rating.
- **Broken promises hurt more than long waits:** the North waits longest (22.5 days) but rates higher than the Northeast, because fewer orders arrive late. Amazonas has the longest wait of all states (26.2 days) but only 2.8% late and ★ 4.22.
- **States with more late orders have lower ratings:** Alagoas (20.9% late, ★ 3.84), Maranhão (17.0%, ★ 3.84), Sergipe (15.0%, ★ 3.91).
- **São Paulo** performs best: fastest delivery (8.7 days), 4.4% late, ★ 4.25.
- **Rio de Janeiro** is the biggest opportunity: Olist's 2nd-largest market (12,211 orders), 11.9% late (**2.7× São Paulo**), rating ★ 3.96.

### Q3: Bulky home categories earn well but rate below average

- Top revenue: **health & beauty** (R$ 1.26M, ★ 4.19), **watches & gifts** (R$ 1.20M, ★ 4.07), **bed, bath & table** (R$ 1.04M, ★ 3.97).
- **High revenue, below-average rating:** bed, bath & table (3rd in revenue, ★ 3.97), computers & accessories (R$ 0.90M, ★ 4.04), furniture & decor (R$ 0.73M, ★ 4.02), telephony (R$ 0.32M, ★ 4.01).
- **Office furniture** has the lowest rating of the top 15 categories (R$ 0.27M, ★ 3.62).
- **Pattern:** bulky home and furniture products (office furniture, home comfort ★ 3.86, bed & bath, furniture & decor) rate lowest: they are harder to ship and more likely to arrive late or damaged.
- Products without a category or description (unknown) also rate lower (★ 3.94), which suggests listing quality matters.
- Best rated: books (★ 4.41–4.50), food and drinks (★ 4.28–4.40), luggage (★ 4.34).

### Q4: Where severe delays (8+ days late) concentrate

- **Customer states:** Rio de Janeiro **871**, São Paulo 555, Bahia 187. Rio has more severe delays than São Paulo, with about 3× fewer orders.
- **Categories:** bed, bath & table **319**, health & beauty 281, sports & leisure 237. Bed, bath & table is also below average in rating (Q3).
- **Seller cities:** São Paulo and **Ibitinga** (a small town in São Paulo state) tie at **184** each. 9 of the top 10 sellers by severe delays are in São Paulo state.
- These are **counts**, so large markets and busy sellers naturally appear. Q2's late **rates** confirm that Rio de Janeiro is a real problem; seller-level rates are a next step.

## 7. Conclusions and Recommendations

**Answer to the main question:** late delivery is the main driver of low ratings. More than half of negative comments are about delivery, and ratings fall from ★ 4.29 to below ★ 2 when orders are more than a week late. The problem is concentrated in the Northeast, in Rio de Janeiro and in bulky home categories. Since 97% of customers order only once, fixing delivery reliability is Olist's main lever for better ratings and, potentially, more repeat customers.

**Recommendations:**

1. **Promise realistic delivery dates, especially in the Northeast and Rio de Janeiro.** Ratings follow broken promises, not long waits (North: 22.5 days, ★ 4.03). A later but kept promise scores better than an early but broken one.
2. **Fix Rio de Janeiro first.** It is the 2nd-largest market, with an 11.9% late rate and the most severe delays (871). Pilot carrier and route changes, and track late rate and rating together.
3. **Act before day 7.** Ratings fall below 2 stars after a week late. Flag orders at risk of being late and contact the customer early.
4. **Review bulky home categories and their sellers.** Bed, bath & table (319 severe delays, ★ 3.97) and office furniture (★ 3.62): better packaging, specialised carriers, and a check of the sellers with the most severe delays (São Paulo, Ibitinga).
5. **Require complete product listings** (category, description, photos), since products without them rate lower.

## 8. Limitations

- **Time period:** data covers September 2016 – October 2018 only; Olist's business has changed since then.
- **Reviews rate the whole order, not each product.** A category's rating is the average rating of orders containing that category.
- **Keyword classification is approximate:** 20.8% of low-score comments matched no keyword, and a comment is counted in one group only (checked in the order: product, delivery, refund, general).
- **Correlation, not causation:** the link between delays and ratings is strong, but other factors may play a role.
- **Q4 uses counts:** large markets and busy sellers naturally have more severe delays; rates per seller were not calculated.

## 9. Next Steps

- Calculate **late-delivery rates per seller**, not just counts.
- Check whether customers with an on-time first order are more likely to **order again** (customer\_unique\_id).
- Measure a **Rio de Janeiro pilot** against similar routes over the same period.
- Translate a sample of comments to **validate the keyword classification**.

## 10. Repository Structure

```plain
├── data/
│   ├── raw/              # Original Kaggle CSVs (not in the repo, see section 3)
│   ├── clean/            # Cleaned tables loaded into MySQL (customers, orders, order_items,
│   │                     #   payments, reviews, products, sellers, translation, state)
│   └── results/          # SQL query results used for the charts
├── notebooks/
│   ├── Data_clean.ipynb      # Data quality checks and cleaning
│   ├── API.ipynb             # IBGE API: states and regions
│   └── load_to_mysql.ipynb   # Load clean CSVs into MySQL
├── sql_scripts/
│   ├── Olist_sql_schema.sql        # MySQL 8.x schema (9 tables, keys, indexes)
│   ├── q1_delivery_reviews.sql     # Q1: delivery delay vs ratings, low-rating reasons
│   ├── q2_state_region.sql         # Q2: regions and states
│   ├── q3_category_analysis.sql    # Q3: revenue vs rating by category
│   └── q4_severe_late_orders.sql   # Q4: severe delays (8+ days late)
├── figures/              # ERM, ERD and Tableau charts
├── slides/               # Final presentation 
├── .gitignore
├── .python-version
├── pyproject.toml
├── uv.lock
└── README.md
```

## 11. Author

**Bindu Madhavi Valmiki** · Ironhack Data Analytics Bootcamp, 2026

Project repository: [github.com/binds210-learn/olist-ecommerce-sql-analysis](https://github.com/binds210-learn/olist-ecommerce-sql-analysis)
