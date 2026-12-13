
import duckdb
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parents[1]

con = duckdb.connect(str(BASE_DIR / "ssb.duckdb"))

sql_file = BASE_DIR / "sql" / "05_analytical_dataset.sql"
sql = sql_file.read_text(encoding="utf-8")

print("SCRIPT STARTED")

# Jalankan setiap statement SQL secara berurutan
statements = [
    s.strip()
    for s in sql.split(";")
    if s.strip()
]

for i, statement in enumerate(statements, start=1):
    result = con.execute(statement)

    if result.description:
        print(f"\n--- QUERY {i} ---")
        print(result.fetchdf())

print("\nSCRIPT FINISHED")

con.close()
