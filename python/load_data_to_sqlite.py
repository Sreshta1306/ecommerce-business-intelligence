
import pandas as pd
import sqlite3
from pathlib import Path

# Get project directory
BASE_DIR = Path(__file__).resolve().parent.parent

# Dataset and database locations
DATA_DIR = BASE_DIR / "data" / "processed"
DB_PATH = BASE_DIR / "database" / "EcommerceDB.db"

# Map CSV filenames to SQL table names
datasets = {
    "clean_customers.csv": "customers",
    "clean_orders.csv": "orders",
    "clean_order_items.csv": "order_items",
    "clean_payments.csv": "payments",
    "clean_products.csv": "products",
    "clean_reviews.csv": "reviews"
}

# Check database and dataset folder
if not DB_PATH.exists():
    raise FileNotFoundError(f"Database not found: {DB_PATH}")

if not DATA_DIR.exists():
    raise FileNotFoundError(f"Dataset folder not found: {DATA_DIR}")

# Connect to database
connection = sqlite3.connect(DB_PATH)

try:
    for csv_file, table_name in datasets.items():

        file_path = DATA_DIR / csv_file

        if not file_path.exists():
            print(f"Missing file: {csv_file}")
            continue

        # Read cleaned CSV
        df = pd.read_csv(file_path)

        # Import data into SQLite
        df.to_sql(
            table_name,
            connection,
            if_exists="replace",
            index=False
        )

        print(f"\nImported: {csv_file}")
        print(f"Table name: {table_name}")
        print(f"Rows: {len(df)}")
        print(f"Columns: {len(df.columns)}")

    print("\nAll available datasets imported!")

except Exception as error:
    print("Import failed:", error)
    raise

finally:
    connection.close()
