# H&M Customer Retention & Purchase Intelligence
## Data Cleaning Decisions

### 1. Purpose

This document records the decisions made during data validation and defines how source data will be handled during warehouse transformation.

The original staging tables will be retained as the raw representation of the loaded datasets. Cleaning and standardization will take place in subsequent warehouse transformations.

---

### 2. Transaction Dataset

**Table:** `staging.stg_transactions`

| Finding | Decision | Reason |
|---|---|---|
| No missing dates | Preserve | No correction required |
| No missing customer IDs | Preserve | No correction required |
| No missing article IDs | Preserve | No correction required |
| No invalid prices (NULL or <= 0) | Preserve | No correction required |
| Sales channels contain values 1 and 2 | Preserve | Both are valid source categories |
| Repeated five-column combinations | Preserve all records | No source transaction ID exists to establish accidental duplication |
| Normalized price values | Preserve and document | Values must not be interpreted as INR revenue |

**Important:** Do not delete repeated transaction combinations. A warehouse-generated technical row key may be introduced if needed, but it will not represent an original source transaction ID.

---

### 3. Customer Dataset

**Table:** `staging.stg_customers`

#### 3.1 Customer identifier

- `customer_id` is unique.
- Preserve as the customer dimension's candidate primary key.
- Do not modify customer identifiers.

#### 3.2 Membership status

Source values:

- ACTIVE
- PRE-CREATE
- LEFT CLUB
- Empty strings

Transformation rule:

- Empty or whitespace-only values become SQL NULL.
- Preserve the three valid source categories.
- Do not remove customers based on membership status.

Example SQL:

```sql
NULLIF(BTRIM(club_member_status), '') AS club_member_status
```

#### 3.3 Fashion news frequency

Source values include:

- NONE
- None
- Regularly
- Monthly
- Empty strings

Transformation rule:

- Empty or whitespace-only values become SQL NULL.
- `NONE` and `None` are standardized to `NONE`.
- Preserve `Regularly` and `Monthly`.
- Preserve unexpected future values rather than silently discarding them.

Example SQL:

```sql
CASE
    WHEN NULLIF(BTRIM(fashion_news_frequency), '') IS NULL
        THEN NULL

    WHEN UPPER(BTRIM(fashion_news_frequency)) = 'NONE'
        THEN 'NONE'

    WHEN BTRIM(fashion_news_frequency) IN ('Regularly', 'Monthly')
        THEN BTRIM(fashion_news_frequency)

    ELSE BTRIM(fashion_news_frequency)
END AS fashion_news_frequency
```

#### 3.4 FN and Active indicators

- Preserve the value `1`.
- Preserve missing values as NULL.
- If represented as Boolean attributes in the warehouse, map `1` to TRUE and NULL to NULL.
- Do not automatically convert NULL to FALSE.

#### 3.5 Age

- Preserve valid ages from 16 to 99.
- Preserve missing ages as NULL.
- Do not replace missing ages with the mean or median.
- Do not remove customers with missing age.

#### 3.6 Postal code

- Preserve as a string attribute.
- Do not convert to a numeric data type because identifiers may contain leading zeros or non-numeric formatting.

---

### 4. Article Dataset

**Table:** `staging.stg_articles`

#### 4.1 Article identifier

- `article_id` is unique.
- Use it as the candidate primary key for the article dimension.
- Preserve the original identifier.

#### 4.2 Product code

- `product_code` is not unique.
- Preserve as an attribute.
- Do not use it as the article dimension's primary key.

#### 4.3 Detail description

- 416 descriptions were imported as empty strings.
- Convert empty or whitespace-only descriptions to SQL NULL during warehouse transformation.
- Preserve populated descriptions.

Example SQL:

```sql
NULLIF(BTRIM(detail_desc), '') AS detail_desc
```

#### 4.4 Other article attributes

- Preserve existing product, colour, department, index, section and garment group attributes.
- Do not remove article records based on their product group.
- Preserve the `Unknown` product group as a source category unless a later analytical requirement justifies a different treatment.

---

### 5. Staging Data Preservation Policy

The staging layer acts as the original loaded representation of the source data.

Therefore:

1. Do not delete source records because of repeated combinations.
2. Do not overwrite original values during initial staging validation.
3. Do not silently replace missing information with assumed values.
4. Apply standardization in warehouse transformation queries.
5. Document every transformation and its business justification.

---

### 6. Warehouse Design Implications

The following decisions will guide warehouse development:

| Source attribute | Warehouse implication |
|---|---|
| `customer_id` | Candidate customer dimension key |
| `article_id` | Candidate article dimension key |
| `product_code` | Non-unique article attribute |
| `t_dat` | Date dimension relationship |
| `sales_channel_id` | Sales channel dimension relationship |
| Transaction source row | Fact table source record |
| Warehouse-generated row key | Technical identifier only, if required |

The final fact table grain and key design will be explicitly documented before implementation.

---

### 7. Limitations

The source data does not provide:

- A unique transaction identifier.
- Marketing campaign exposure.
- Customer acquisition source.
- Product inventory or stockout information.
- Product margin or profit.
- Actual INR transaction amounts.

Consequently, the project will focus on observed purchasing behaviour, repeat purchasing and retention patterns. It will not claim to establish marketing causality or actual profitability.