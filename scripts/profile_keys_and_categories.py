import pandas as pd
from pathlib import Path

DATA_DIR = Path("data/raw")

articles = pd.read_csv(DATA_DIR / "articles.csv", dtype=str)
customers = pd.read_csv(DATA_DIR / "customers.csv", dtype=str)

# 1. Identifier validation
print("\n========== ARTICLE IDENTIFIERS ==========")

for col in ["article_id", "product_code"]:
    print(f"\n{col}")
    print("Unique values:", articles[col].nunique())
    print("Duplicate values:", articles[col].duplicated().sum())

print("\nArticles per product_code:")
print(articles.groupby("product_code")["article_id"].count().describe())

print("\n========== CUSTOMER IDENTIFIERS ==========")

print("Unique customer IDs:", customers["customer_id"].nunique())
print("Duplicate customer IDs:", customers["customer_id"].duplicated().sum())

# 2. Customer categorical distributions
print("\n========== CUSTOMER CATEGORIES ==========")

categorical_cols = [
    "FN",
    "Active",
    "club_member_status",
    "fashion_news_frequency",
]

for col in categorical_cols:
    print(f"\n{col}:")
    print(customers[col].value_counts(dropna=False))

# 3. Age validation
print("\n========== AGE ==========")

age = pd.to_numeric(customers["age"], errors="coerce")

print("Minimum age:", age.min())
print("Maximum age:", age.max())
print("Distinct ages:", age.nunique())
print("\nAge distribution:")
print(age.describe(percentiles=[0.25, 0.50, 0.75]))

raw_age = customers["age"]
age = pd.to_numeric(raw_age, errors="coerce")

missing_age = raw_age.isna().sum()
invalid_age = (raw_age.notna() & age.isna()).sum()

print("Missing age:", missing_age)
print("Invalid non-numeric age:", invalid_age)