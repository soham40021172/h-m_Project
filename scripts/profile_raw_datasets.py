import pandas as pd
from pathlib import Path

DATA_DIR = Path("data/raw")

files = {
    "articles": DATA_DIR / "articles.csv",
    "customers": DATA_DIR / "customers.csv",
}

for name, file_path in files.items():
    df = pd.read_csv(file_path, dtype=str)

    print(f"\n{'=' * 50}")
    print(f"DATASET: {name.upper()}")
    print(f"{'=' * 50}")

    print("Rows:", len(df))
    print("Columns:", len(df.columns))
    print("\nColumn names:")
    print(df.columns.tolist())

    print("\nMissing values:")
    print(df.isnull().sum())

    print("\nDuplicate rows:", df.duplicated().sum())