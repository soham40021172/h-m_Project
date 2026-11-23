import pandas as pd
from pathlib import Path

FILE_PATH = Path("data/raw/transactions_train.csv")
CHUNK_SIZE = 500_000

total_rows = 0
missing_counts = None
channel_counts = {}
min_date = None
max_date = None
min_price = float("inf")
max_price = float("-inf")
price_sum = 0
price_count = 0

for chunk in pd.read_csv(
    FILE_PATH,
    chunksize=CHUNK_SIZE,
    dtype={
        "customer_id": "str",
        "article_id": "str",
        "sales_channel_id": "str",
    },
):
    total_rows += len(chunk)

    # Missing values
    current_missing = chunk.isna().sum()

    if missing_counts is None:
        missing_counts = current_missing
    else:
        missing_counts += current_missing

    # Date range
    dates = pd.to_datetime(chunk["t_dat"], errors="coerce")

    chunk_min = dates.min()
    chunk_max = dates.max()

    min_date = chunk_min if min_date is None else min(min_date, chunk_min)
    max_date = chunk_max if max_date is None else max(max_date, chunk_max)

    # Price statistics
    prices = pd.to_numeric(chunk["price"], errors="coerce")

    min_price = min(min_price, prices.min())
    max_price = max(max_price, prices.max())

    price_sum += prices.sum()
    price_count += prices.count()

    # Sales channel distribution
    counts = chunk["sales_channel_id"].value_counts()

    for channel, count in counts.items():
        channel_counts[channel] = (
            channel_counts.get(channel, 0) + count
        )

print("\n========== TRANSACTION PROFILE ==========")

print("Total rows:", total_rows)

print("\nMissing values:")
print(missing_counts)

print("\nDate range:")
print("Minimum:", min_date)
print("Maximum:", max_date)

print("\nPrice:")
print("Minimum:", min_price)
print("Maximum:", max_price)
print("Mean:", price_sum / price_count)

print("\nSales channel distribution:")
print(channel_counts)