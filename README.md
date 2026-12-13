# Zaman Serisi Analizi: Aylık Satış Serisi (1985–1991)

Bu proje, 1985–1991 dönemine ait aylık satış (`satis`) zaman serisinin durağanlığının incelenmesi, Box-Jenkins (ARIMA/SARIMA) yaklaşımıyla aday modellerin oluşturulup karşılaştırılması, kalıntıların akgürültü varsayımının test edilmesi ve ileriye dönük öngörü üretilmesi amacıyla hazırlanmıştır[cite: 1, 393, 394]. Çalışmada metodolojik çerçeve olarak Cem Kadılar ve Hatice Öncel Çekim'in *SPSS ve R Uygulamalı Zaman Serileri Analizine Giriş* kaynağı esas alınmıştır[cite: 27, 28].

## 1. Veri Seti Özeti
- **Değişken:** `satis` (zaman ekseni için `year_`, `month_`, `date_` değişkenleri tanımlı)[cite: 1, 393]
- **Frekans / Periyot:** Aylık veri, mevsimsel periyot `s = 12`[cite: 1, 46, 394]
- **Dönem / Gözlem Sayısı:** Ocak 1985 – Aralık 1991 (`JAN 1985` – `DEC 1991`, 84 aylık gözlem)[cite: 1, 394]
- **Kaynak / Not:** Zaman serileri uygulaması kapsamında kullanılan aylık satış verisi (`7.b. uygulama.sav` / `.csv`)[cite: 1, 393]

## 2. Analiz Adımları
1. **İlk İnceleme ve Zaman Grafiği:** Zaman serisi grafiği incelendiğinde seride yukarı yönlü genel bir artış eğilimi (trend) ve her yıl sonuna doğru belirginleşen düzenli bir mevsimsel dalgalanma gözlemlenmiştir[cite: 46, 394].
2. **ACF / PACF ve Durağanlaştırma:** Ham serinin ACF ve PACF grafiklerinde trend etkisi ve periyot katlarında (12, 24, 36. gecikmeler) mevsimsel sıçramalar görüldüğünden 1. fark (`d = 1`) ve 1. mevsimsel fark (`D = 1`, `s = 12`) uygulanarak serinin durağanlığı kontrol edilmiştir[cite: 54, 395, 396, 397, 398].
3. **Aday Modeller ve Eleme:** Durağanlaşmış serinin ACF ve PACF grafiklerindeki gecikme davranışlarına göre aday ARIMA/SARIMA modelleri kurulmuş; parametre anlamlılığı (`Sig. < 0.05`), kalıntıların akgürültü yapısı (Ljung-Box testinde `Sig. > 0.05`) ve bilgi kriteri (en düşük `Normalized BIC`) ölçütleriyle değerlendirilmiştir[cite: 7, 23, 59, 397, 398].
4. **Öngörü ve Raporlama:** Seçilen nihai model ile ileriye dönük öngörü değerleri ve alt/üst güven sınırları üretilmiş, gözlenen ve tahmin değerlerinin uyumu raporlanmıştır[cite: 23, 24].

## 3. Model Karşılaştırma Özeti
| Aday Model | Parametreler | Kalıntılar (Akgürültü) | Normalized BIC | Durum |
| :--- | :--- | :--- | :--- | :--- |
| `ARIMA(0,1,1)(0,1,1)12` | `MA(1)` anlamlı (`Sig. < 0.001`), mevsimsel `MA(1)` anlamsız (`Sig. = 0.639`) | Değerlendirildi | Karşılaştırma adayı | Anlamsız mevsimsel terim nedeniyle elendi[cite: 400] |
| `ARIMA(0,1,1)(0,1,0)12` | `MA(1)` anlamlı (`Sig. < 0.001`) | Akgürültü (`Ljung-Box Sig. = 0.221 > 0.05`) | `11.225` | Geçerli ve tutumlu aday model[cite: 401] |
| `ARIMA(0,1,1)(1,1,0)12` | `MA(1)` anlamlı (`Sig. < 0.001`), mevsimsel `AR(1)` anlamsız (`Sig. = 0.662`) | Değerlendirildi | Karşılaştırma adayı | Anlamsız mevsimsel terim nedeniyle elendi[cite: 402] |

## 4. Temel Bulgular ve Öngörü
- **Seçilen Model:** Mevsimsel fark ve 1. fark (`d = 1, D = 1, s = 12`) altında anlamlı kısa dönem hareketli ortalama yapısına ve akgürültü kalıntılara (`Ljung-Box Sig. = 0.221 > 0.05`) sahip sade model (`ARIMA(0,1,1)(0,1,0)12`, `Normalized BIC = 11.225`) öne çıkmıştır[cite: 397, 401].
- **Özet Yorum:** Seri güçlü yıllık mevsimsel döngü ve yukarı yönlü eğilim sergilemektedir; fark işlemleri sonrasında elde edilen model kalıntılarında otokorelasyon kalmadığı görülmüş ve seçilen modelle ileri dönem öngörüleri güven sınırlarıyla birlikte raporlanmıştır[cite: 23, 24, 59, 394, 397].

## 5. Repo Yapısı ve Kullanım
- `data/`: Analizde kullanılan `.csv` (veya `.sav`) satış veri seti[cite: 1, 393]
- `code/`: Veri hazırlama, durağanlık kontrolü, modelleme ve öngörü adımlarını içeren `.R` kod dosyası[cite: 90, 94, 97]
- `report/`: Hazırlanan analiz raporunun `.pdf` ve `.docx` sürümleri

R kodunu çalıştırmak için ilgili `.R` dosyasını R / RStudio üzerinde açıp `forecast` ve veri okuma paketlerinin yüklü olduğundan emin olmalı ve `data/` klasöründeki `.csv` dosya yolunu çalışma dizinine göre kontrol etmelisin[cite: 90, 92, 97].