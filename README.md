# Zaman Serisi Analizi: Euro Truck Simulator 2 (ETS2)

Euro Truck Simulator 2 (ETS2) oyununun Steam platformundaki aylık ortalama oyuncu sayılarının zaman serisi yöntemleriyle incelendiği bu projede; trend, mevsimsellik ve otokorelasyon yapıları değerlendirilmiş, farklı modelleme yaklaşımları karşılaştırılarak uygun tahmin modeli belirlenmiştir.

Çalışma, Hacettepe Üniversitesi İstatistik Bölümü İST 489 – Zaman Serileri Analizi dersi kapsamında hazırlanmıştır.

## Proje Hakkında

- **Proje:** Euro Truck Simulator 2 Aylık Ortalama Oyuncu Sayısı Analizi
- **Veri dönemi:** Ocak 2013 – Haziran 2022
- **Gözlem sayısı:** 114
- **Veri frekansı:** Aylık
- **Mevsimsel periyot:** 12
- **Programlama dili:** R
- **Temel metodoloji:** Zaman serisi analizi ve Box-Jenkins yaklaşımı

## Veri Seti

Çalışmada Euro Truck Simulator 2 oyununun Steam platformunda kaydedilen aylık ortalama oyuncu sayıları kullanılmıştır.

Veri seti Ocak 2013 ile Haziran 2022 arasındaki 114 aylık gözlemi içermektedir. Eksik gözlem bulunmamaktadır.

Özet istatistikler:

| İstatistik | Değer |
|---|---:|
| Gözlem sayısı | 114 |
| Minimum | 488,02 |
| Maksimum | 28.667,30 |
| Ortalama | 12.888 |
| Medyan | 14.008 |
| Standart sapma | 7.323,09 |

Veri kaynağı: SteamCharts / SteamDB – Euro Truck Simulator 2 Monthly Average Players (Kaggle veri seti).

## Uygulanan Analiz Yöntemleri

### 1. Zaman Serisinin İncelenmesi

- Zaman serisi grafiği
- Özet istatistikler
- Otokorelasyon fonksiyonu (ACF)
- Kısmi otokorelasyon fonksiyonu (PACF)

### 2. Durağanlaştırma

- Mevsimsel fark alma (D = 1)
- Birinci dereceden fark alma (d = 1)
- Fark alınmış serinin ACF ve PACF grafiklerinin incelenmesi

### 3. Ayrıştırma Modelleri

- Toplamsal ayrıştırma
- Çarpımsal ayrıştırma

### 4. Mevsimsel Regresyon Modelleri

- Toplamsal mevsimsel regresyon
- Çarpımsal mevsimsel regresyon
- Harmonik terimler kullanılarak mevsimsel yapının modellenmesi

### 5. Üstel Düzleştirme Yöntemleri

- Toplamsal Winters yöntemi: ETS(A,A,A)
- Çarpımsal Winters yöntemi: ETS(M,A,M)

### 6. Box-Jenkins Yöntemi

- ARIMA/SARIMA aday modellerinin belirlenmesi
- Parametre anlamlılıklarının incelenmesi
- AIC ve BIC bilgi kriterleriyle model karşılaştırması
- Artıkların ACF ve PACF analizleri
- Ljung-Box testi ile akgürültü varsayımının kontrolü
- Nihai model ile 12 aylık öngörü

## Model Karşılaştırması ve Bulgular

Uygulanan yöntemler, artıkların akgürültü özelliği ve bilgi kriterleri dikkate alınarak değerlendirilmiştir.

| Yöntem / Model | BIC | AIC | Ljung-Box p (lag 42) |
|---|---:|---:|---:|
| Toplamsal Winters ETS(A,A,A) | 2310,49 | 2263,98 | 0,2290 |
| Çarpımsal Winters ETS(M,A,M) | 2462,08 | 2415,56 | 0,9086 |
| SARIMA(1,1,1)(2,1,0)[12] | **1826,94** | **1813,86** | **0,2953** |

Ayrıştırma ve mevsimsel regresyon modellerinde artıkların akgürültü varsayımını sağlamadığı görülmüştür.

Winters modellerinin her ikisi de Ljung-Box testi açısından geçerli bulunmuştur. Ancak bilgi kriterleri bakımından toplamsal Winters modeli daha başarılıdır.

Box-Jenkins yaklaşımıyla belirlenen SARIMA modeli ise en düşük AIC ve BIC değerlerine ulaşmış ve artık analizlerinde akgürültü varsayımını sağlamıştır.

### Nihai Model

**ARIMA(1,1,1)(2,1,0)[12]**

Modelin seçiminde dört anlamlı parametreye sahip olması, düşük bilgi kriterleri ve artıkların akgürültü özelliği belirleyici olmuştur.

- BIC: 1826,94
- AIC: 1813,86
- Ljung-Box p-değeri (lag 24): 0,1927
- Ljung-Box p-değeri (lag 42): 0,2953
- MAPE: %8,07
- MAE: 1.084,64
- RMSE: 1.658,41

### 12 Aylık Öngörü

Seçilen SARIMA modeli kullanılarak Temmuz 2022 – Haziran 2023 dönemi için 12 aylık ileriye dönük öngörü üretilmiştir.

Model, serinin geçmişteki yükselen trendini ve mevsimsel hareketlerini dikkate alarak gelecek dönem oyuncu sayılarının tahmin edilmesini sağlamıştır.

## Kullanılan Teknolojiler ve Paketler

- **R:** İstatistiksel analiz ve modelleme
- `readr`: Veri setinin okunması
- `forecast`: Zaman serisi modelleme ve öngörü
- `lmtest`: İstatistiksel testler
- `stats`: Temel istatistiksel işlemler

## Proje Dosya Yapısı

```text
zaman-serisi-analizi/
│
├── data/
│   └── ETS2_monthly_players_2013-2022.csv
│
├── code/
│   └── IST489_Analiz.R
│
├── report/
│   ├── IST489_Rapor.pdf
│   └── IST489_Rapor.docx
│
└── README.md
```

## Çalıştırma

Projeyi bilgisayarınıza indirdikten sonra:

1. R veya RStudio ortamında projeyi açın.
2. Gerekli paketleri yükleyin:

```r
install.packages(c("readr", "forecast", "lmtest"))
```

3. R kodunda veri dosyasının yolunu proje ana dizinine göre ayarlayın:

```r
dosya_yolu <- "data/ETS2_monthly_players_2013-2022.csv"
```

4. `code/IST489_Analiz.R` dosyasını çalıştırın.

**Not:** Veri dosyasının doğru okunabilmesi için R çalışma dizininin proje ana dizini olması gerekir.

## Kaynakça

1. Kadılar, C. ve Öncel Çekim, H. (2024). *SPSS ve R Uygulamalı Zaman Serileri Analizine Giriş* (4. Baskı). Seçkin Yayıncılık.
2. SteamCharts / SteamDB. Euro Truck Simulator 2 Monthly Average Players (2013–2022). Kaggle veri seti.

---

**Hazırlayan:** Muzaffer Kaan Karcı  
**Üniversite:** Hacettepe Üniversitesi  
**Bölüm:** İstatistik  
**Ders:** İST 489 – Zaman Serileri Analizi
