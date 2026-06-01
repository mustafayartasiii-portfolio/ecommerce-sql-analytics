# 📊 SQL Analiz Sonuçları

`queries.sql` dosyasındaki sorguların `retail.db` üzerinde çalıştırılmış çıktıları.


## Soru 1: Aylık ciro ve bir önceki aya göre büyüme oranı (MoM Growth)

```
  month   revenue  prev_month  mom_growth_pct
2024-01 356387.77         NaN             NaN
2024-02 299816.79   356387.77           -15.9
2024-03 284276.99   299816.79            -5.2
2024-04 252502.39   284276.99           -11.2
2024-05 233122.19   252502.39            -7.7
2024-06 210900.70   233122.19            -9.5
2024-07 198946.38   210900.70            -5.7
2024-08 198486.32   198946.38            -0.2
2024-09 167463.71   198486.32           -15.6
2024-10 157834.69   167463.71            -5.7
2024-11 115613.47   157834.69           -26.8
2024-12  36063.13   115613.47           -68.8
```


## Soru 2: Müşteri başına toplam harcama ve harcama bazlı yüzdelik dilim (decile)

```
 CustomerID  total_spent  order_count  spend_decile
      13346      3085.70           18             1
      12940      2968.15           19             1
      15377      2945.32           18             1
      14005      2882.42           16             1
      13156      2873.70           18             1
      16123      2737.19           17             1
      13502      2725.28           19             1
      14363      2685.84           18             1
      15253      2674.95           19             1
      14155      2588.74           19             1
      16341      2585.14           19             1
      15876      2581.05           19             1
      12468      2570.75           17             1
      15076      2562.08           16             1
      13108      2551.86           19             1
```


## Soru 3: En çok gelir getiren 10 ürün ve toplam ciro içindeki payı

```
StockCode                         Description  total_qty   revenue  pct_of_total
    22720    SET OF 3 CAKE TINS PANTRY DESIGN      76974 390979.31         15.57
    47566                       PARTY BUNTING      75616 360414.91         14.35
    21730   GLASS STAR FROSTED T-LIGHT HOLDER      75457 328779.21         13.09
   84029G KNITTED UNION FLAG HOT WATER BOTTLE      78119 271464.52         10.81
    71053                 WHITE METAL LANTERN      76876 266656.18         10.62
   84406B      CREAM CUPID HEARTS COAT HANGER      75873 214102.28          8.53
    22086      PAPER CHAIN KIT 50'S CHRISTMAS      76774 200955.71          8.00
   85123A  WHITE HANGING HEART T-LIGHT HOLDER      75732 198133.19          7.89
    22633              HAND WARMER UNION JACK      77125 146342.97          5.83
    84879       ASSORTED COLOUR BIRD ORNAMENT      77118 133586.25          5.32
```


## Soru 4: Ülke bazında müşteri sayısı, ortalama sepet ve ciro sıralaması

```
       Country  customers  orders    revenue  avg_order_value  revenue_rank
United Kingdom       2209   11443 1381933.02           120.77             1
       Germany        443    2225  269623.24           121.18             2
        Turkey        303    1751  220003.61           125.64             3
        France        325    1595  194445.62           121.91             4
         Spain        233    1167  141247.73           121.03             5
   Netherlands        214    1166  138112.71           118.45             6
         Italy        148     744   91992.99           123.65             7
       Belgium        120     612   74055.61           121.01             8
```


## Soru 5: RFM benzeri müşteri analizi — Recency, Frequency, Monetary (SQL ile)

```
  segment  customers  avg_recency  avg_frequency  avg_monetary  total_revenue
Champions        702         36.0           11.0       1339.51      940334.15
    Loyal        854         85.0            6.3        763.67      652174.14
  At Risk        898        256.0            4.7        559.85      502744.53
  Regular        697        140.0            3.6        432.79      301652.42
     Lost        844        293.0            1.1        135.67      114509.29
```


## Soru 6: Müşterinin ilk siparişi (cohort) ve tekrar satın alma davranışı

```
cohort_month  cohort_size  repeat_rate
     2024-01         1933        0.841
     2024-02          843        0.807
     2024-03          492        0.768
     2024-04          275        0.736
     2024-05          186        0.610
     2024-06          124        0.541
     2024-07           68        0.447
     2024-08           48        0.505
     2024-09           17        0.346
     2024-10            8        0.333
     2024-11            1        0.500
```
