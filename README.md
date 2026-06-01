# 🗄️ E-Ticaret SQL Analitik Projesi

Online perakende işlem verisi üzerinde **gerçek iş sorularını** ileri SQL teknikleriyle (CTE, Window Functions, JOIN, tarih fonksiyonları) çözen analitik proje. SQLite veritabanı kullanır.

---

## 🎯 Amaç
Ham işlem verisinden iş kararlarını destekleyecek içgörüler çıkarmak: gelir trendi, en değerli müşteriler, ürün performansı, pazar sıralaması ve müşteri elde tutma.

## ⚙️ Kurulum & Çalıştırma
```bash
pip install -r requirements.txt
python build_database.py      # CSV'yi SQLite veritabanına yükler (retail.db)
python run_queries.py         # tüm sorguları çalıştırır, results.md üretir

# Alternatif (SQLite CLI varsa):
sqlite3 retail.db < queries.sql
```

## 📁 Dosyalar
| Dosya | Açıklama |
|---|---|
| `build_database.py` | `online_retail.csv` → SQLite (`retail.db`), indeksler dahil |
| `queries.sql` | 6 analitik sorgu (CTE, window functions, JOIN) |
| `run_queries.py` | Sorguları çalıştırır, sonuçları `results.md`'ye yazar |
| `results.md` | Çalıştırılmış sorgu çıktıları |
| `online_retail.csv` | İşlem veri seti (~61K satır, 3.995 müşteri, 8 ülke) |

## 🔍 Sorgular ve Kullanılan Teknikler

| # | Soru | SQL Tekniği | İş Değeri |
|---|---|---|---|
| 1 | Aylık ciro + MoM büyüme | `CTE` + `LAG()` | Gelir momentumu takibi |
| 2 | Müşteri harcama decile'ı | `CTE` + `NTILE(10)` | En değerli %10 (Pareto) |
| 3 | En çok gelir getiren ürünler | `SUM() OVER ()` oran | Stok & pazarlama önceliği |
| 4 | Ülke bazında ciro sıralaması | `RANK()` + agg | Pazar önceliklendirme |
| 5 | SQL ile RFM segmentasyonu | `CTE` + `CASE` + tarih | Müşteri segment tablosu |
| 6 | Cohort & tekrar satın alma | `ROW_NUMBER()`, `FIRST_VALUE()` | Elde tutma (retention) |

## 📈 Örnek İçgörüler (gerçek çıktılardan)

- **Gelir trendi:** Aylık ciro yıl boyunca düşüş eğiliminde; en sert kayıp Kasım→Aralık (`-68.8%`) — sezonsal kampanya ihtiyacına işaret.
- **Pareto:** En üst decile müşteriler kişi başı ₺2.500+ harcıyor — sadakat programı önceliği.
- **Ürün konsantrasyonu:** İlk 3 ürün toplam cironun ~%43'ünü oluşturuyor.
- **Pazar:** Birleşik Krallık cironun büyük kısmını sağlasa da Türkiye en yüksek ortalama sepet değerine (`₺125.6`) sahip.
- **Segmentasyon:** "Champions" (702 müşteri) toplam cironun en büyük dilimini (~₺940K) yaratıyor.

## 🛠 Teknolojiler
`SQLite` · `SQL (CTE, Window Functions, JOIN)` · `Python (pandas, sqlite3)`

## 📌 Not
Veri seti, ağ erişimi gerektirmeden projenin uçtan uca çalışabilmesi için gerçekçi müşteri davranışı taklit edilerek üretilmiştir; şema UCI "Online Retail" veri seti ile uyumludur.

---
**Mustafa Yartaş** · [mustafaayartasii@gmail.com](mailto:mustafaayartasii@gmail.com)
