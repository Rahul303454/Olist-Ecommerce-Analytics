import os
import sqlite3
import time
import pandas as pd

WORKSPACE = r"G:\Ecommerce-Sales-analysis"
DB_PATH = os.path.join(WORKSPACE, "ecommerce.db")
DATASETS_DIR = os.path.join(WORKSPACE, "datasets")
SQL_DIR = os.path.join(WORKSPACE, "sql")

FILE_TABLE_MAPPING = [
    ("olist_orders_dataset.csv", "raw_orders"),
    ("olist_customers_dataset.csv", "raw_customers"),
    ("olist_order_items_dataset.csv", "raw_order_items"),
    ("olist_order_payments_dataset.csv", "raw_order_payments"),
    ("olist_order_reviews_dataset.csv", "raw_order_reviews"),
    ("olist_products_dataset.csv", "raw_products"),
    ("olist_sellers_dataset.csv", "raw_sellers"),
    ("olist_geolocation_dataset.csv", "raw_geolocation"),
    ("product_category_name_translation.csv", "raw_category_translation"),
]

def run():
    print("=" * 70)
    print("STARTING DATABASE INITIALIZATION & INGESTION")
    print(f"Target Database: {DB_PATH}")
    print("=" * 70)
    start_total = time.time()

    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()

    # Step 1: Execute Schema DDL
    print("\n[Step 1/4] Executing 01_create_schema.sql...")
    with open(os.path.join(SQL_DIR, "01_create_schema.sql"), "r", encoding="utf-8") as f:
        cursor.executescript(f.read())
    conn.commit()
    print(" Schema and indexes initialized successfully.")

    # Step 2: Load Raw Datasets
    print("\n[Step 2/4] Ingesting raw CSV files into SQLite staging tables...")
    for filename, table_name in FILE_TABLE_MAPPING:
        csv_path = os.path.join(DATASETS_DIR, filename)
        t0 = time.time()
        print(f"  -> Ingesting {filename} into {table_name}...", end=" ", flush=True)
        
        # Load CSV preserving original data types
        df = pd.read_csv(csv_path, low_memory=False)
        df.to_sql(table_name, conn, if_exists="append", index=False)
        elapsed = time.time() - t0
        print(f"Done ({len(df):,} rows in {elapsed:.2f}s)")

    conn.commit()

    # Step 3: Create Dimension & Mart Views
    print("\n[Step 3/4] Creating cleaned dimensional and aggregated fact views...")
    print("  -> Executing 02_cleaning_and_dimensions.sql...", end=" ", flush=True)
    with open(os.path.join(SQL_DIR, "02_cleaning_and_dimensions.sql"), "r", encoding="utf-8") as f:
        cursor.executescript(f.read())
    print("Done.")

    print("  -> Executing 03_aggregated_marts.sql...", end=" ", flush=True)
    with open(os.path.join(SQL_DIR, "03_aggregated_marts.sql"), "r", encoding="utf-8") as f:
        cursor.executescript(f.read())
    print("Done.")
    conn.commit()

    # Step 4: Run Targeted Validation Queries
    print("\n[Step 4/4] Running automated validation queries from 04_validation_queries.sql...")
    with open(os.path.join(SQL_DIR, "04_validation_queries.sql"), "r", encoding="utf-8") as f:
        sql_content = f.read()

    # Split queries by semicolon to execute and display results sequentially
    statements = [stmt.strip() for stmt in sql_content.split(";") if stmt.strip()]

    all_passed = True
    print("\n" + "=" * 70)
    print("VALIDATION EXECUTION RESULTS")
    print("=" * 70)

    for stmt in statements:
        try:
            res_df = pd.read_sql_query(stmt, conn)
            # If statement has only 1 row and 1 column, it might be a header test name
            if len(res_df.columns) == 1 and len(res_df) == 1:
                print(f"\n>>> {res_df.iloc[0, 0]}")
            else:
                print(res_df.to_string(index=False))
        except Exception as e:
            print(f"Error executing statement: {e}\nStatement: {stmt[:100]}...")
            all_passed = False

    conn.close()
    total_time = time.time() - start_total
    print("\n" + "=" * 70)
    print(f"DATABASE INITIALIZATION COMPLETED IN {total_time:.2f}s")
    print("=" * 70)

if __name__ == "__main__":
    run()
