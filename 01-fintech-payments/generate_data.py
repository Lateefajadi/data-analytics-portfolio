"""Generate a synthetic payments dataset for portfolio practice.
All names and values are fictional. Run: python3 generate_data.py
"""
import csv, random, datetime as dt
from pathlib import Path

random.seed(42)
OUT = Path(__file__).parent / "data"
OUT.mkdir(exist_ok=True)

N_CUSTOMERS, N_MERCHANTS, N_TXN = 2000, 300, 40000
START = dt.date(2025, 1, 1)
DAYS = 365

REGIONS = ["Lagos", "Abuja", "Port Harcourt", "Kano", "Ibadan", "Enugu"]
SEGMENTS = [("Retail", 0.70), ("Premium", 0.20), ("Business", 0.10)]
CATEGORIES = ["Groceries", "Fuel", "Restaurants", "Electronics", "Travel", "Utilities", "Pharmacy", "Fashion", "Online Services"]
CAT_WEIGHTS = [20, 12, 14, 6, 7, 10, 8, 10, 13]
CHANNELS = [("POS", 0.45), ("Online", 0.35), ("Mobile", 0.20)]
STATUSES = [("Approved", 0.93), ("Declined", 0.07)]
DECLINE_REASONS = ["Insufficient funds", "Card limit exceeded", "Suspected fraud", "Expired card"]

def weighted(pairs):
    items, weights = zip(*pairs)
    return random.choices(items, weights=weights)[0]

customers = []
for i in range(1, N_CUSTOMERS + 1):
    signup = START - dt.timedelta(days=random.randint(0, 900))
    customers.append({
        "customer_id": f"C{i:05d}",
        "signup_date": signup.isoformat(),
        "region": random.choice(REGIONS),
        "segment": weighted(SEGMENTS),
        "age_band": random.choice(["18-25", "26-35", "36-45", "46-55", "56+"]),
    })

merchants = []
for i in range(1, N_MERCHANTS + 1):
    cat = random.choices(CATEGORIES, weights=CAT_WEIGHTS)[0]
    merchants.append({
        "merchant_id": f"M{i:04d}",
        "merchant_name": f"{cat} Store {i:03d}",
        "category": cat,
        "risk_tier": random.choices(["Low", "Medium", "High"], weights=[70, 22, 8])[0],
    })

# Amount ranges (NGN) by category
AMOUNT_RANGE = {
    "Groceries": (3000, 45000), "Fuel": (5000, 30000), "Restaurants": (2000, 25000),
    "Electronics": (15000, 450000), "Travel": (20000, 300000), "Utilities": (2000, 60000),
    "Pharmacy": (1500, 20000), "Fashion": (5000, 120000), "Online Services": (1000, 80000),
}

transactions = []
for i in range(1, N_TXN + 1):
    cust = random.choice(customers)
    m = random.choice(merchants)
    d = START + dt.timedelta(days=random.randint(0, DAYS - 1))
    hour = random.choices(range(24), weights=[1,1,1,1,1,2,3,5,7,8,8,8,9,9,8,8,8,8,9,9,7,5,3,2])[0]
    ts = dt.datetime.combine(d, dt.time(hour, random.randint(0, 59)))
    lo, hi = AMOUNT_RANGE[m["category"]]
    amount = round(random.uniform(lo, hi), 2)
    status = weighted(STATUSES)
    reason = random.choice(DECLINE_REASONS) if status == "Declined" else ""
    transactions.append({
        "transaction_id": f"T{i:07d}",
        "customer_id": cust["customer_id"],
        "merchant_id": m["merchant_id"],
        "transaction_ts": ts.isoformat(sep=" ", timespec="seconds"),
        "amount_ngn": amount,
        "channel": weighted(CHANNELS),
        "status": status,
        "decline_reason": reason,
    })

# Chargebacks: ~2% of approved transactions, more likely on High risk merchants and Online channel
merch_risk = {m["merchant_id"]: m["risk_tier"] for m in merchants}
chargebacks = []
cb_id = 1
for t in transactions:
    if t["status"] != "Approved":
        continue
    p = 0.02
    if merch_risk[t["merchant_id"]] == "High": p *= 3
    if t["channel"] == "Online": p *= 1.5
    if random.random() < p:
        txn_date = dt.datetime.fromisoformat(t["transaction_ts"]).date()
        opened = txn_date + dt.timedelta(days=random.randint(3, 60))
        chargebacks.append({
            "chargeback_id": f"CB{cb_id:05d}",
            "transaction_id": t["transaction_id"],
            "opened_date": opened.isoformat(),
            "reason": random.choice(["Unrecognised transaction", "Duplicate charge", "Service not received", "Incorrect amount"]),
            "outcome": random.choices(["Won by merchant", "Lost by merchant", "Pending"], weights=[45, 40, 15])[0],
        })
        cb_id += 1

def write(name, rows):
    path = OUT / f"{name}.csv"
    with path.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader(); w.writerows(rows)
    print(f"{name}.csv: {len(rows):,} rows")

write("customers", customers)
write("merchants", merchants)
write("transactions", transactions)
write("chargebacks", chargebacks)
