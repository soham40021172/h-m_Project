# H&M Customer Retention & Purchase Intelligence
## Data Quality Report

### 1. Overview

This report documents the data-quality investigation performed on the three source datasets after loading them into PostgreSQL staging tables.

| Dataset | Staging table | Total records | Columns |
|---|---|---:|---:|
| Transactions | `staging.stg_transactions` | 31,788,324 | 5 |
| Customers | `staging.stg_customers` | 1,371,980 | 7 |
| Articles | `staging.stg_articles` | 105,542 | 25 |
| **Total** | | **33,265,846** | **37** |

The objective was to verify data completeness, identifier uniqueness, valid values, repeated records and potential inconsistencies introduced during data loading.

---

### 2. Transaction Dataset

**Table:** `staging.stg_transactions`

#### 2.1 Basic validation

| Check | Result |
|---|---:|
| Total records | 31,788,324 |
| Earliest transaction date | 2018-09-20 |
| Latest transaction date | 2020-09-22 |
| Missing dates | 0 |
| Missing customer IDs | 0 |
| Missing article IDs | 0 |
| Invalid prices (NULL or <= 0) | 0 |
| Invalid sales channels | 0 |

#### 2.2 Sales channel distribution

| Sales channel | Records | Percentage |
|---|---:|---:|
| Channel 2 | 22,379,862 | 70.40% |
| Channel 1 | 9,408,462 | 29.60% |

These percentages represent transaction-record counts, not unique customers or revenue.

#### 2.3 Repeated transaction combinations

The dataset does not contain a unique source transaction identifier.

An investigation grouped records using all five available columns:

- `t_dat`
- `customer_id`
- `article_id`
- `price`
- `sales_channel_id`

| Metric | Result |
|---|---:|
| Repeated five-column groups | 2,543,908 |
| Records belonging to repeated groups | 5,518,813 |
| Excess repeated occurrences | 2,974,905 |
| Excess occurrences as a percentage of all records | 9.36% |

These results identify repeated combinations of observable values. They do not prove accidental duplication because separate purchase events may have identical recorded attributes.

**Decision:** Preserve all 31,788,324 original transaction rows. No deduplication is performed.

#### 2.4 Important limitation

The source has no transaction ID. A warehouse-generated row key, if required, will be a technical identifier and must not be presented as an original purchase ID.

The `price` column is normalized and must not be interpreted directly as INR revenue or profit.

---

### 3. Customer Dataset

**Table:** `staging.stg_customers`

#### 3.1 Basic validation

| Check | Result |
|---|---:|
| Total records | 1,371,980 |
| Distinct customer IDs | 1,371,980 |
| Missing customer IDs | 0 |
| Missing postal codes | 0 |
| Missing ages | 15,861 |
| Invalid ages outside 16–99 | 0 |

Customer IDs are unique in the source dataset.

#### 3.2 Customer membership status

| Original value | Customer count | Percentage |
|---|---:|---:|
| ACTIVE | 1,272,491 | 92.75% |
| PRE-CREATE | 92,960 | 6.78% |
| Empty string | 6,062 | 0.44% |
| LEFT CLUB | 467 | 0.03% |

The 6,062 missing membership values were stored as empty strings rather than SQL NULLs.

#### 3.3 Fashion news frequency

| Original value | Customer count |
|---|---:|
| NONE | 877,711 |
| None | 2 |
| Regularly | 477,416 |
| Monthly | 842 |
| Empty string | 16,009 |

The two values `NONE` and `None` differ only in capitalization. The 16,009 empty strings represent unavailable information.

#### 3.4 FN and Active indicators

| Column | Value | Customer count |
|---|---|---:|
| FN | 1 | 476,930 |
| FN | NULL | 895,050 |
| Active | 1 | 464,404 |
| Active | NULL | 907,576 |

Missing values must not automatically be interpreted as FALSE.

#### 3.5 Age distribution

| Metric | Result |
|---|---:|
| Minimum age | 16 |
| Maximum age | 99 |
| Average age | 36.39 |
| Median age | 32 |
| First quartile | 24 |
| Third quartile | 49 |
| Missing ages | 15,861 |
| Invalid ages | 0 |

Missing ages will not be imputed using the mean.

---

### 4. Article Dataset

**Table:** `staging.stg_articles`

#### 4.1 Basic validation

| Check | Result |
|---|---:|
| Total records | 105,542 |
| Distinct article IDs | 105,542 |
| Duplicate article IDs | 0 |
| Missing article IDs | 0 |
| Missing product codes | 0 |
| Missing product names | 0 |

All 25 article columns were checked for SQL NULL values. The 416 missing descriptions were subsequently identified as empty strings.

#### 4.2 Article identifiers

| Metric | Result |
|---|---:|
| Total article records | 105,542 |
| Distinct product codes | 47,224 |
| Additional rows sharing product codes | 58,318 |

`article_id` is unique and is the candidate primary key for the article dimension.

`product_code` is not unique and must not be used as the article primary key.

#### 4.3 Product group distribution

| Product group | Article count |
|---|---:|
| Garment Upper body | 42,741 |
| Garment Lower body | 19,812 |
| Garment Full body | 13,292 |
| Accessories | 11,158 |
| Underwear | 5,490 |
| Shoes | 5,283 |
| Swimwear | 3,127 |
| Socks & Tights | 2,442 |
| Nightwear | 1,899 |
| Unknown | 121 |
| Underwear/nightwear | 54 |
| Cosmetic | 49 |
| Bags | 25 |
| Items | 17 |
| Furniture | 13 |
| Garment and Shoe care | 9 |
| Stationery | 5 |
| Interior textile | 3 |
| Fun | 2 |
| **Total** | **105,542** |

#### 4.4 Missing descriptions

| Description status | Records |
|---|---:|
| SQL NULL | 0 |
| Empty strings | 416 |
| Populated descriptions | 105,126 |

The 416 empty descriptions will be standardized to SQL NULL during warehouse transformation.

---

### 5. Overall Findings

The staging investigation identified:

1. All three datasets were loaded with the expected record counts.
2. Customer IDs and article IDs are unique in their respective source tables.
3. The transaction table contains repeated combinations across all five available columns.
4. Empty strings were used to represent missing information in selected customer and article fields.
5. The transaction price is normalized and is not an INR monetary amount.
6. No source transaction identifier is available.

### 6. Conclusion

The three staging tables have passed the core structural and data-quality checks performed for this project.

The identified issues will be handled through documented warehouse transformation rules. Original staging records will remain unchanged.

This report describes the checks performed and their results. It does not claim that every possible business anomaly or source-data issue has been eliminated.