"""Run every query in queries.sql and print the first rows of each."""
import sqlite3
from pathlib import Path

ROOT = Path(__file__).parent
con = sqlite3.connect(ROOT / "ecommerce.db")

for block in (ROOT / "queries.sql").read_text().split(";"):
    sql = block.strip()
    if not sql:
        continue
    cur = con.execute(sql)
    rows = cur.fetchall()
    print("\n" + sql.splitlines()[0])
    print(" | ".join(d[0] for d in cur.description))
    for row in rows[:12]:
        print(" | ".join(str(v) for v in row))
    print(f"({len(rows)} rows)")
con.close()
