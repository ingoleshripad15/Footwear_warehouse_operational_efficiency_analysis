
import csv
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
# 2. DATASET PATH
# =====================================================

BASE_PATH = Path(
    r"C:\Users\LENOVO\Desktop\Placement_project\Enterprise Operational Efficiency & Process Analysis\data\Raw\Order Picking Dataset from a Warehouse of a Footwear Manufacturing Company"
)

CHUNK_SIZE = 2000

# =====================================================
# 3. TWO REMAINING FILES
# =====================================================

IMPORT_CONFIG = [
    {
        "file": "Storage_Location.csv",
        "table": "stg_storage_location",
        "expected_columns": [
            "originalLocation",
            "position",
            "x",
            "y",
            "z"
        ]
    },

    {
        "file": "Random_Storage.csv",
        "table": "stg_random_storage",
        "expected_columns": [
            "originalLocation"
        ] + [f"slot_{i}" for i in range(1, 19)]
    }
]

# =====================================================
# 4. DETECT DELIMITER USING EXPECTED COLUMN COUNT
# =====================================================

def detect_delimiter(file_path, expected_count):

    candidates = [",", ";", "\t", "|"]

    valid_delimiters = []

    for delimiter in candidates:

        try:
            with open(
                file_path,
                "r",
                encoding="utf-8-sig",
                newline=""
            ) as file:

                reader = csv.reader(
                    file,
                    delimiter=delimiter,
                    quotechar='"'
                )

                rows = []

                for row in reader:
                    if row:
                        rows.append(row)

                    if len(rows) >= 6:
                        break

                if len(rows) < 2:
                    continue

                # Header and sample data rows must have
                # the expected number of columns.
                if all(
                    len(row) == expected_count
                    for row in rows
                ):
                    valid_delimiters.append(delimiter)

        except Exception:
            continue

    if len(valid_delimiters) == 1:
        return valid_delimiters[0]

    if len(valid_delimiters) == 0:
        raise ValueError(
            f"No delimiter produced exactly "
            f"{expected_count} columns in {file_path.name}. "
            "Inspect the raw CSV before importing."
        )

    raise ValueError(
        f"Multiple possible delimiters found for "
        f"{file_path.name}: {valid_delimiters}. "
        "Inspect the raw CSV to choose the correct one."
    )


# =====================================================
# 5. IMPORT FUNCTION
# =====================================================

def import_file(conn, cursor, config):

    file_path = BASE_PATH / config["file"]
    table = config["table"]
    columns = config["expected_columns"]

    print("\n" + "=" * 60)
    print("FILE:", config["file"])
    print("TABLE:", table)

    if not file_path.exists():
        raise FileNotFoundError(file_path)

    # Check existing records
    cursor.execute(
        f"SELECT COUNT(*) FROM `{table}`"
    )

    existing_rows = cursor.fetchone()[0]

    if existing_rows > 0:
        raise RuntimeError(
            f"{table} already contains {existing_rows:,} rows. "
            "Import stopped to prevent duplicates. "
            "Check whether these are partial or complete imports."
        )

    # Detect correct delimiter
    delimiter = detect_delimiter(
        file_path,
        len(columns)
    )

    print("Detected delimiter:", repr(delimiter))

    # Validate header
    header = pd.read_csv(
        file_path,
        sep=delimiter,
        encoding="utf-8-sig",
        quotechar='"',
        nrows=0
    )

    if len(header.columns) != len(columns):
        raise ValueError(
            f"Expected {len(columns)} columns, "
            f"found {len(header.columns)}."
        )

    # Prepare SQL
    column_names = ", ".join(
        f"`{col}`" for col in columns
    )

    placeholders = ", ".join(
        ["%s"] * len(columns)
    )

    sql = f"""
        INSERT INTO `{table}` ({column_names})
        VALUES ({placeholders})
    """

    total_rows = 0

    # Read and insert all rows in batches
    for chunk in pd.read_csv(
        file_path,
        sep=delimiter,
        encoding="utf-8-sig",
        dtype=str,
        chunksize=CHUNK_SIZE,
        keep_default_na=False,
        quotechar='"',
        on_bad_lines="error"
    ):

        if len(chunk.columns) != len(columns):
            raise ValueError(
                f"Unexpected column count in a data batch: "
                f"{len(chunk.columns)}"
            )

        chunk = chunk.replace("", None)

        rows = list(
            chunk.itertuples(index=False, name=None)
        )

        cursor.executemany(sql, rows)
        conn.commit()

        total_rows += len(rows)

        print(
            f"Inserted {total_rows:,} rows "
            f"into {table}"
        )

    print("IMPORT SUCCESSFUL:", table)
    print("Total imported:", f"{total_rows:,}")

    return total_rows


# =====================================================
# 6. MAIN
# =====================================================

def main():

    conn = None
    cursor = None

    try:

        print("Connecting to MySQL...")

        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()

        print("MySQL connected successfully!")

        for config in IMPORT_CONFIG:

            import_file(
                conn,
                cursor,
                config
            )

        print("\nBoth remaining files imported successfully!")

    except Exception as error:

        if conn:
            conn.rollback()

        print("\nIMPORT ERROR:")
        print(error)

        print(
            "Previously committed batches, if any, "
            "remain in MySQL. Check counts before retrying."
        )

    finally:

        if cursor:
            cursor.close()

        if conn and conn.is_connected():
            conn.close()

        print("\nDatabase connection closed.")


if __name__ == "__main__":
    main()
