import pandas as pd
from pathlib import Path

DATA_DIR = Path("data/raw")
CHUNK_SIZE = 500_000

# Load only identifiers, not complete dimension datasets
customer_ids = set(
    pd.read_csv(
        DATA_DIR / "customers.csv",
        usecols=["customer_id"],
        dtype=str
    )["customer_id"]
)

article_ids = set(
    pd.read_csv(
        DATA_DIR / "articles.csv",
        usecols=["article_id"],
        dtype=str
    )["article_id"]
)

print("Customer IDs loaded:", len(customer_ids))
print("Article IDs loaded:", len(article_ids))

missing_customer_rows = 0
missing_article_rows = 0

unknown_customers = set()
unknown_articles = set()

invalid_prices = 0
invalid_dates = 0
invalid_channels = 0

for chunk in pd.read_csv(
    DATA_DIR / "transactions_train.csv",
    chunksize=CHUNK_SIZE,
    dtype={
        "customer_id": str,
        "article_id": str,
        "sales_channel_id": str,
    }
):
    # Customer reference validation
    missing_customers = ~chunk["customer_id"].isin(customer_ids)

    missing_customer_rows += missing_customers.sum()

    unknown_customers.update(
        chunk.loc[missing_customers, "customer_id"].unique()
    )

    # Article reference validation
    missing_articles = ~chunk["article_id"].isin(article_ids)

    missing_article_rows += missing_articles.sum()

    unknown_articles.update(
        chunk.loc[missing_articles, "article_id"].unique()
    )

    # Price validation
    prices = pd.to_numeric(chunk["price"], errors="coerce")

    invalid_prices += (
        prices.isna() | (prices <= 0)
    ).sum()

    # Date validation
    dates = pd.to_datetime(chunk["t_dat"], errors="coerce")

    invalid_dates += dates.isna().sum()

    # Channel validation
    invalid_channels += (
        ~chunk["sales_channel_id"].isin(["1", "2"])
    ).sum()


print("\n========== REFERENTIAL INTEGRITY ==========")

print("Transactions referencing missing customers:",
      missing_customer_rows)

print("Distinct missing customer IDs:",
      len(unknown_customers))

print("Transactions referencing missing articles:",
      missing_article_rows)

print("Distinct missing article IDs:",
      len(unknown_articles))

print("\n========== VALIDATION ==========")

print("Invalid prices:", invalid_prices)
print("Invalid dates:", invalid_dates)
print("Invalid sales channels:", invalid_channels)