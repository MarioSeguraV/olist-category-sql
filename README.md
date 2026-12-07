# Olist Category Analytics in SQL

SQL analysis of the [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), focused on computing and printing hardware categories and framed as category-management questions: revenue and mix, pricing, freight burden, and data quality.

Built with **DuckDB**. Every business question is a standalone, commented `.sql` file that states its grain, scope and takeaways.

> **Status: work in progress.** Phase 1 (SQL analysis) is under way; Phase 2 (visualization) is planned. See the [roadmap](#roadmap).

## Business scope

Olist exposes product categories but no product names, so I mapped four categories into four hardware segments. This mapping is an **assumption**, kept in one lookup table (`sql/01_brand_scope.sql`) so it can be changed in a single place.

| Segment | Olist category |
|---|---|
| PC | `computers` |
| Peripherals | `computers_accessories` |
| Audio / Headsets | `audio` |
| Printing & Imaging | `tablets_printing_image` |

All amounts are in Brazilian reais (BRL).

## Key findings so far

### Revenue and mix by segment (Q1, Q2)

| Segment | Orders | Items | Income (BRL) | Share of income | Avg item price | Avg freight | Freight / price |
|---|---:|---:|---:|---:|---:|---:|---:|
| Peripherals | 6,689 | 7,827 | 911,954 | 76.4% | 116.51 | 18.82 | ~16% |
| PC | 181 | 203 | 222,963 | 18.7% | 1,098.34 | 48.45 | ~4% |
| Audio / Headsets | 350 | 364 | 50,689 | 4.2% | 139.25 | 15.69 | ~11% |
| Printing & Imaging | 79 | 83 | 7,528 | 0.6% | n/a | n/a | n/a |
| **Total** | | | **1,193,134** | | | | |

- Peripherals drive volume and most of the income, while PC carries a ticket roughly nine times higher on a tiny order count.
- PC has the highest absolute freight cost but the lowest freight-to-price ratio. Freight weighs far more on a low-priced peripheral than on a PC.
- Printing & Imaging is excluded from the price and freight analysis: 83 items is below the 100-item threshold and too small a sample to conclude anything.
- Orders are **not additive across segments**: one order can contain items from several segments.
- Freight-to-price ratios are computed from segment averages, so treat them as orders of magnitude.

### Data quality findings (Q3)

| Check | Result | Impact |
|---|---|---|
| Orders with no items | 775 of 99,441 (0.78%): 603 `unavailable`, 164 `canceled`, 5 `created`, 2 `invoiced`, 1 `shipped` | The 3 invoiced/shipped orders are real inconsistencies. Revenue metrics start from `order_items`, so they are unaffected. |
| Products with no category | 610 products (~2%), tied to 1,451 orders and ~179.5k BRL in sales | They cannot be assigned to a segment, so segment totals may be understated. |
| Categories with no English translation | 13 products, including 3 from a gaming-PC category | The translation join drops them. **Left unfixed on purpose** to keep results reproducible from the raw data. Documented as a known limitation. |
| Delivery date earlier than purchase date | 0 orders | No issue found. |

## Known limitations

- The segment mapping is an approximation based on category names only.
- Time-series questions use delivered orders only.
- Products with no category, and the gaming-PC products without a translation, fall outside the segments.

## SQL techniques used

Multi-table joins, anti-joins (`LEFT JOIN ... IS NULL`), aggregation with `HAVING`, `COUNT(DISTINCT ...)` with attention to grain, date truncation and CTEs. Window functions, ranking and query performance analysis are next.

## Roadmap

**Phase 1: SQL analysis**
- [x] Q1: income and orders by segment
- [x] Q2: average price and freight by segment
- [x] Q3: data quality checks
- [x] Q4: monthly income and orders by segment
- [ ] Month-over-month growth with `LAG`
- [ ] Top categories per quarter with `RANK`
- [ ] Seller concentration per category
- [ ] Running totals and moving-average anomaly detection
- [ ] Freight burden, ratings vs sales, delivery delays
- [ ] Query performance with `EXPLAIN ANALYZE`

**Phase 2: visualization**
- [ ] Dashboard on top of the SQL results (Power BI or Python)

## How to run

1. Download the dataset from Kaggle (*Brazilian E-Commerce Public Dataset by Olist*) and place the CSV files in a `data/` folder. The data is not included in this repository.
2. Install [DuckDB](https://duckdb.org/).
3. From the project folder:
   ```bash
   duckdb olist.db
   ```
4. Inside DuckDB, build the tables and the segment mapping:
   ```sql
   .read sql/00_load.sql
   .read sql/01_brand_scope.sql
   ```
5. Run any question, for example:
   ```sql
   .read sql/<question_file>.sql
   ```

## Repository layout

```
sql/        one commented file per question, plus the load and scope scripts
data/       Olist CSV files (not tracked)
olist.db    DuckDB database (not tracked)
```

## Credits

Dataset: Olist, *Brazilian E-Commerce Public Dataset by Olist*, published on Kaggle. Refer to the dataset page for its license and terms.

Author: Mario ([@MarioSeguraV](https://github.com/MarioSeguraV))
