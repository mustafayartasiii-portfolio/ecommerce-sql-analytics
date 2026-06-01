"""
run_queries.py
---------------
queries.sql icindeki tum analitik sorgulari retail.db uzerinde calistirir,
sonuclari konsola yazar ve results.md dosyasina kaydeder.

Calistirma:
    python run_queries.py
"""

import re
import sqlite3
import pandas as pd

DB = "retail.db"
SQL_FILE = "queries.sql"
OUT_MD = "results.md"


def parse_queries(path: str):
    """queries.sql dosyasini yorum baslikli bloklara ayirir."""
    text = open(path, encoding="utf-8").read()
    # "-- SORU N: baslik" satirlarina gore bol
    parts = re.split(r"-- SORU \d+:[^\n]*\n", text)[1:]
    titles = re.findall(r"-- SORU \d+:([^\n]*)", text)
    queries = []
    for title, block in zip(titles, parts):
        # Yorum satirlarini at, sadece SQL'i birak
        sql = "\n".join(l for l in block.splitlines() if not l.strip().startswith("--"))
        sql = sql.strip().rstrip(";")
        if sql:
            queries.append((title.strip(), sql))
    return queries


def main() -> None:
    conn = sqlite3.connect(DB)
    queries = parse_queries(SQL_FILE)

    md = ["# 📊 SQL Analiz Sonuçları\n",
          "`queries.sql` dosyasındaki sorguların `retail.db` üzerinde çalıştırılmış çıktıları.\n"]

    for i, (title, sql) in enumerate(queries, 1):
        print(f"\n{'='*70}\nSORU {i}: {title}\n{'='*70}")
        df = pd.read_sql_query(sql, conn)
        print(df.to_string(index=False))
        md.append(f"\n## Soru {i}: {title}\n")
        md.append("```\n" + df.head(15).to_string(index=False) + "\n```\n")

    conn.close()
    open(OUT_MD, "w", encoding="utf-8").write("\n".join(md))
    print(f"\n[+] Tum sonuclar -> {OUT_MD}")


if __name__ == "__main__":
    main()
