"""Create ecommerce.db from schema.sql and fill it with synthetic data."""
import random
import sqlite3
from datetime import date, timedelta
from pathlib import Path

ROOT = Path(__file__).parent
START, END = date(2025, 1, 1), date(2025, 12, 31)

CITIES = ["Hyderabad", "Bengaluru", "Chennai", "Mumbai", "Pune", "Delhi"]
FIRST = ["Aarav", "Diya", "Ishaan", "Meera", "Kabir", "Ananya", "Rohan", "Sneha", "Vikram", "Priya"]
LAST = ["Reddy", "Sharma", "Iyer", "Patel", "Nair", "Gupta", "Rao", "Singh"]
PRODUCTS = [
    ("Wireless Mouse", "Electronics", 599), ("Keyboard", "Electronics", 1199),
    ("Headphones", "Electronics", 1999), ("Power Bank", "Electronics", 1299),
    ("T-Shirt", "Fashion", 499), ("Jeans", "Fashion", 1499), ("Sneakers", "Fashion", 2499),
    ("Water Bottle", "Home", 349), ("Desk Lamp", "Home", 899), ("Backpack", "Home", 1099),
    ("SQL Handbook", "Books", 450), ("Python Guide", "Books", 550),
]


def random_date(lo, hi):
    return lo + timedelta(days=random.randint(0, (hi - lo).days))


def main():
    random.seed(42)  # same data on every run
    con = sqlite3.connect(ROOT / "ecommerce.db")
    con.executescript((ROOT / "schema.sql").read_text())

    signups = {}
    for cid in range(1, 201):
        signups[cid] = random_date(START, date(2025, 9, 30))
        con.execute("INSERT INTO customers VALUES (?,?,?,?)",
                    (cid, f"{random.choice(FIRST)} {random.choice(LAST)}",
                     random.choice(CITIES), signups[cid].isoformat()))

    con.executemany("INSERT INTO products VALUES (?,?,?,?)",
                    [(i, *p) for i, p in enumerate(PRODUCTS, 1)])

    for oid in range(1, 1501):
        cid = random.randint(1, 190)  # last 10 customers never order
        status = random.choices(["Delivered", "Cancelled", "Returned"], [85, 10, 5])[0]
        con.execute("INSERT INTO orders VALUES (?,?,?,?)",
                    (oid, cid, random_date(signups[cid], END).isoformat(), status))
        for pid in random.sample(range(1, len(PRODUCTS) + 1), random.randint(1, 4)):
            con.execute("INSERT INTO order_items VALUES (?,?,?,?)",
                        (oid, pid, random.randint(1, 3), PRODUCTS[pid - 1][2]))

    con.commit()
    con.close()
    print("Built ecommerce.db")


if __name__ == "__main__":
    main()
