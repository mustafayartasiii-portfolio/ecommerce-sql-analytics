"""
build_database.py
------------------
online_retail.csv dosyasini SQLite veritabanina (retail.db) yukler.
Temiz bir analiz tablosu olusturur: iadeler ve eksik musteriler ayiklanir.

Calistirma:
    python build_database.py
"""

import sqlite3
import pandas as pd

CSV = "online_retail.csv"
DB = "retail.db"


def main() -> None:
    df = pd.read_csv(CSV, parse_dates=["InvoiceDate"])
    df = df.dropna(subset=["CustomerID"])
    df = df[(df["Quantity"] > 0) & (df["UnitPrice"] > 0)].copy()
    df["CustomerID"] = df["CustomerID"].astype(int)
    df["TotalPrice"] = (df["Quantity"] * df["UnitPrice"]).round(2)
    df["InvoiceDate"] = df["InvoiceDate"].dt.strftime("%Y-%m-%d %H:%M:%S")

    conn = sqlite3.connect(DB)
    df.to_sql("transactions", conn, if_exists="replace", index=False)

    # Sorgu performansi icin indeksler
    cur = conn.cursor()
    cur.execute("CREATE INDEX IF NOT EXISTS idx_customer ON transactions(CustomerID)")
    cur.execute("CREATE INDEX IF NOT EXISTS idx_invoice ON transactions(InvoiceNo)")
    cur.execute("CREATE INDEX IF NOT EXISTS idx_date ON transactions(InvoiceDate)")
    conn.commit()

    n = cur.execute("SELECT COUNT(*) FROM transactions").fetchone()[0]
    c = cur.execute("SELECT COUNT(DISTINCT CustomerID) FROM transactions").fetchone()[0]
    conn.close()
    print(f"Veritabani olusturuldu: {DB}")
    print(f"  transactions tablosu: {n:,} satir | {c:,} musteri | 3 indeks")


if __name__ == "__main__":
    main()
