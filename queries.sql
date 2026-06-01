-- ============================================================================
--  E-TİCARET SATIŞ ANALİZİ — SQL Analitik Sorgular
--  Veritabanı: retail.db (SQLite)  |  Tablo: transactions
--  Teknikler: CTE, Window Functions, JOIN, Aggregation, Date Functions
--  Çalıştırma: sqlite3 retail.db < queries.sql
-- ============================================================================


-- ----------------------------------------------------------------------------
-- SORU 1: Aylık ciro ve bir önceki aya göre büyüme oranı (MoM Growth)
-- Teknik: CTE + LAG() window function
-- İş değeri: Gelir trendini ve momentum kaybını/kazancını izlemek
-- ----------------------------------------------------------------------------
WITH monthly AS (
    SELECT
        strftime('%Y-%m', InvoiceDate) AS month,
        ROUND(SUM(TotalPrice), 2)      AS revenue
    FROM transactions
    GROUP BY month
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS prev_month,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
        / LAG(revenue) OVER (ORDER BY month), 1
    ) AS mom_growth_pct
FROM monthly
ORDER BY month;


-- ----------------------------------------------------------------------------
-- SORU 2: Müşteri başına toplam harcama ve harcama bazlı yüzdelik dilim (decile)
-- Teknik: CTE + NTILE() window function
-- İş değeri: En değerli %10 müşteriyi (10. decile) tespit etmek (Pareto)
-- ----------------------------------------------------------------------------
WITH customer_spend AS (
    SELECT
        CustomerID,
        ROUND(SUM(TotalPrice), 2)        AS total_spent,
        COUNT(DISTINCT InvoiceNo)        AS order_count
    FROM transactions
    GROUP BY CustomerID
)
SELECT
    CustomerID,
    total_spent,
    order_count,
    NTILE(10) OVER (ORDER BY total_spent DESC) AS spend_decile
FROM customer_spend
ORDER BY total_spent DESC
LIMIT 15;


-- ----------------------------------------------------------------------------
-- SORU 3: En çok gelir getiren 10 ürün ve toplam ciro içindeki payı
-- Teknik: Aggregation + window function (toplam üzerinden oran)
-- İş değeri: Stok ve pazarlama önceliklendirmesi
-- ----------------------------------------------------------------------------
SELECT
    StockCode,
    Description,
    SUM(Quantity)                                              AS total_qty,
    ROUND(SUM(TotalPrice), 2)                                  AS revenue,
    ROUND(100.0 * SUM(TotalPrice) / SUM(SUM(TotalPrice)) OVER (), 2) AS pct_of_total
FROM transactions
GROUP BY StockCode, Description
ORDER BY revenue DESC
LIMIT 10;


-- ----------------------------------------------------------------------------
-- SORU 4: Ülke bazında müşteri sayısı, ortalama sepet ve ciro sıralaması
-- Teknik: Aggregation + RANK() window function
-- İş değeri: Pazar önceliklendirme ve coğrafi büyüme analizi
-- ----------------------------------------------------------------------------
SELECT
    Country,
    COUNT(DISTINCT CustomerID)                          AS customers,
    COUNT(DISTINCT InvoiceNo)                            AS orders,
    ROUND(SUM(TotalPrice), 2)                            AS revenue,
    ROUND(SUM(TotalPrice) / COUNT(DISTINCT InvoiceNo), 2) AS avg_order_value,
    RANK() OVER (ORDER BY SUM(TotalPrice) DESC)          AS revenue_rank
FROM transactions
GROUP BY Country
ORDER BY revenue DESC;


-- ----------------------------------------------------------------------------
-- SORU 5: RFM benzeri müşteri analizi — Recency, Frequency, Monetary (SQL ile)
-- Teknik: CTE + tarih farkı + JOIN (alt sorgu ile snapshot)
-- İş değeri: Segmentasyon için temel RFM tablosunu doğrudan SQL'de üretmek
-- ----------------------------------------------------------------------------
WITH snapshot AS (
    SELECT DATE(MAX(InvoiceDate), '+1 day') AS snap_date FROM transactions
),
rfm AS (
    SELECT
        t.CustomerID,
        CAST(julianday((SELECT snap_date FROM snapshot))
             - julianday(MAX(t.InvoiceDate)) AS INTEGER) AS recency_days,
        COUNT(DISTINCT t.InvoiceNo)                       AS frequency,
        ROUND(SUM(t.TotalPrice), 2)                       AS monetary
    FROM transactions t
    GROUP BY t.CustomerID
)
SELECT
    CASE
        WHEN recency_days <= 60  AND frequency >= 6 THEN 'Champions'
        WHEN recency_days <= 120 AND frequency >= 3 THEN 'Loyal'
        WHEN recency_days >  180 AND frequency >= 3 THEN 'At Risk'
        WHEN recency_days >  180 AND frequency <  3 THEN 'Lost'
        ELSE 'Regular'
    END AS segment,
    COUNT(*)                  AS customers,
    ROUND(AVG(recency_days))  AS avg_recency,
    ROUND(AVG(frequency), 1)  AS avg_frequency,
    ROUND(AVG(monetary), 2)   AS avg_monetary,
    ROUND(SUM(monetary), 2)   AS total_revenue
FROM rfm
GROUP BY segment
ORDER BY total_revenue DESC;


-- ----------------------------------------------------------------------------
-- SORU 6: Müşterinin ilk siparişi (cohort) ve tekrar satın alma davranışı
-- Teknik: Window function (FIRST_VALUE, ROW_NUMBER) + CTE
-- İş değeri: Müşteri yaşam döngüsü ve elde tutma (retention) ölçümü
-- ----------------------------------------------------------------------------
WITH ordered AS (
    SELECT
        CustomerID,
        InvoiceNo,
        DATE(InvoiceDate) AS order_date,
        ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY InvoiceDate) AS order_seq,
        FIRST_VALUE(DATE(InvoiceDate))
            OVER (PARTITION BY CustomerID ORDER BY InvoiceDate) AS first_order
    FROM (SELECT DISTINCT CustomerID, InvoiceNo, InvoiceDate FROM transactions)
)
SELECT
    strftime('%Y-%m', first_order)            AS cohort_month,
    COUNT(DISTINCT CustomerID)                AS cohort_size,
    ROUND(AVG(CASE WHEN order_seq > 1 THEN 1.0 ELSE 0.0 END), 3) AS repeat_rate
FROM ordered
GROUP BY cohort_month
ORDER BY cohort_month;
