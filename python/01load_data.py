
import pandas as pd
import mysql.connector
from pathlib import Path
from getpass import getpass

# =====================================================
# 1. DATABASE CONFIGURATION
# =====================================================

print("Enter your MySQL root password:")
password = getpass("Enter MySQL password: ")

DB_CONFIG = {
    "host": "127.0.0.1",
    "port": 3306,
    "user": "root",
    "password": "@pass@",
    "database": "warehouse_efficiency"
}


print("MySQL connection successful!")

# =====================================================
# 2. CSV FOLDER PATH
# =====================================================

BASE_PATH = Path(
    r"C:\Users\LENOVO\Desktop\Placement_project\Enterprise Operational Efficiency & Process Analysis\data\Raw\Order Picking Dataset from a Warehouse of a Footwear Manufacturing Company"
)

# =====================================================
# 3. BATCH SIZE
# =====================================================

CHUNK_SIZE = 2000

# =====================================================
# 4. CSV TO MYSQL TABLE MAPPING
# Column order is based on the source CSV structure.
# =====================================================

IMPORT_CONFIG = [

    {
        "file": "Customer_Order.csv",
        "table": "stg_customer_order",
        "columns": [
            "codCustomer",
            "orderNumber",
            "orderToCollect",
            "Reference",
            "size_us",
            "quantity_units",
            "creationDate",
            "waveNumber",
            "operator"
        ]
    },

    {
        "file": "Picking_Wave.csv",
        "table": "stg_picking_wave",
        "columns": [
            "waveNumber",
            "reference",
            "size_us",
            "quantityToPick",
            "locations",
            "operator"
        ]
    },

    {
        "file": "Product.csv",
        "table": "stg_product",
        "columns": [
            "product_reference",
            "ABC_code",
            "sector"
        ]
    },


    {
        "file": "Dedicated_Storage.csv",
        "table": "stg_dedicated_storage",
        "columns": [
            "Location",
            "XYZCOD"
        ] + [f"slot_{i}" for i in range(1, 19)]
    },

    {
        "file": "Class_Based_Storage.csv",
        "table": "stg_class_based_storage",
        "columns": [
            "Location",
            "ABCCOD"
        ] + [f"slot_{i}" for i in range(1, 19)]
    },

    {
        "file": "Hybrid_Storage.csv",
        "table": "stg_hybrid_storage",
        "columns": [
            "Location",
            "XYZCOD"
        ] + [f"slot_{i}" for i in range(1, 19)]
    },

    {
        "file": "Support_Points_Navigation.csv",
        "table": "stg_navigation_points",
        "columns": [
            "points_specified",
            "labels"
        ]
    }

]


# =====================================================
# 5. IMPORT FUNCTION
# =====================================================

def import_csv(cursor, conn, config):

    file_path = BASE_PATH / config["file"]
    table = config["table"]
    columns = config["columns"]

    print("\n" + "=" * 60)
    print("Importing:", config["file"])
    print("Target table:", table)

    if not file_path.exists():
        raise FileNotFoundError(f"CSV not found: {file_path}")

    # Check target table is empty to prevent duplicate imports
    cursor.execute(f"SELECT COUNT(*) FROM `{table}`")
    existing_rows = cursor.fetchone()[0]

    if existing_rows > 0:
        raise RuntimeError(
            f"{table} already contains {existing_rows} rows. "
            "Import stopped to prevent duplicate records."
        )

    # Check CSV column count before importing
    header = pd.read_csv(
        file_path,
        sep=";",
        encoding="utf-8-sig",
        nrows=0
    )

    if len(header.columns) != len(columns):
        raise ValueError(
            f"Column mismatch in {config['file']}: "
            f"CSV has {len(header.columns)} columns, "
            f"but mapping expects {len(columns)}."
        )

    # Prepare INSERT query
    column_names = ", ".join(f"`{col}`" for col in columns)
    placeholders = ", ".join(["%s"] * len(columns))

    sql = f"""
        INSERT INTO `{table}` ({column_names})
        VALUES ({placeholders})
    """

    total_rows = 0

    # Read the complete CSV in batches
    for chunk in pd.read_csv(
        file_path,
        sep=";",
        encoding="utf-8-sig",
        dtype=str,
        chunksize=CHUNK_SIZE,
        keep_default_na=False,
        quotechar='"',
        on_bad_lines="error"
    ):

        # Convert empty strings to SQL NULL
        chunk = chunk.replace("", None)

        # Convert rows into tuples
        rows = list(
            chunk.itertuples(index=False, name=None)
        )

        # Insert the complete batch
        cursor.executemany(sql, rows)

        # Commit this batch
        conn.commit()

        total_rows += len(rows)

        print(
            f"Inserted {total_rows:,} rows into {table}"
        )

    print(f"COMPLETED: {table}")
    print(f"Total imported rows: {total_rows:,}")

    return total_rows


# =====================================================
# 6. MAIN EXECUTION
# =====================================================

def main():

    conn = None
    cursor = None

    try:

        print("Connecting to MySQL...")

        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()

        print("MySQL connection successful!")

        results = []

        for config in IMPORT_CONFIG:

            count = import_csv(
                cursor,
                conn,
                config
            )

            results.append({
                "CSV File": config["file"],
                "MySQL Table": config["table"],
                "Imported Rows": count
            })

        print("\n" + "=" * 60)
        print("ALL NINE CSV FILES IMPORTED SUCCESSFULLY")
        print("=" * 60)

        for result in results:
            print(
                result["MySQL Table"],
                "->",
                f"{result['Imported Rows']:,} rows"
            )

    except Exception as error:

        if conn:
            conn.rollback()

        print("\nIMPORT ERROR:")
        print(error)

        print(
            "\nPreviously committed batches remain in MySQL. "
            "Do not rerun blindly; check table counts first."
        )

    finally:

        if cursor:
            cursor.close()

        if conn and conn.is_connected():
            conn.close()

        print("\nDatabase connection closed.")


if __name__ == "__main__":
    main()
