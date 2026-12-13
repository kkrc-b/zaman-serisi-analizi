# ==============================================================================
# IST 489 - ZAMAN SERILERI ANALIZI ODEVI
# Veri Seti: Euro Truck Simulator 2 (ETS2) Aylik Ortalama Oyuncu Sayisi
# Donem: Ocak 2013 - Haziran 2022 (114 Gozlem, Aylik, Frekans = 12)

# Gerekli paketler
# install.packages("readr")
# install.packages("forecast")
# install.packages("lmtest")

library(readr)
library(forecast)
library(lmtest)
library(stats)

# ------------------------------------------------------------------------------
# 1. VERI SETININ YUKLENMESI VE OZET ISTATISTIKLER
# ------------------------------------------------------------------------------
ets2_veri_seti <- read_csv("C:/Users/kaan/Desktop/odev/ETS2_monthly_players_2013-2022.csv")
names(ets2_veri_seti) <- c("Tarih", "Oyuncu_Sayisi")


n <- nrow(ets2_veri_seti) # 114 gozlem
ts_degerler <- as.numeric(ets2_veri_seti$Oyuncu_Sayisi)
ets2_ts <- ts(ts_degerler, start = c(2013, 1), frequency = 12)

print(head(ets2_veri_seti, 15))
cat("--- VERI OZETI ---\n")
print(summary(ets2_veri_seti))
cat("Standart Sapma:", round(sd(ts_degerler), 2), "\n")

# ------------------------------------------------------------------------------
# 2. ZAMAN SERISI GRAFIGI, ACF VE PACF ANALIZI
# ------------------------------------------------------------------------------
ts.plot(ets2_ts,
        main = "ETS2 Aylik Ortalama Oyuncu Sayisi Zaman Serisi (2013-2022)",
        xlab = "Yil",
        ylab = "Ortalama Oyuncu Sayisi",
        col = "darkblue",
        lwd = 2)

Acf(ets2_ts, lag.max = 42, ylim = c(-1, 1), lwd = 3,
    main = "ETS2 Oyuncu Sayisi - ACF", col = "darkblue")

Pacf(ets2_ts, lag.max = 42, ylim = c(-1, 1), lwd = 3,
     main = "ETS2 Oyuncu Sayisi - PACF", col = "darkred")

# ------------------------------------------------------------------------------
# 3. DURAGANLASTIRMA (D = 1, d = 1)
# ------------------------------------------------------------------------------
# Adim 1: Mevsimsel fark (D = 1, lag = 12)
d_mevsim <- diff(ets2_ts, lag = frequency(ets2_ts), differences = 1)

par(mfrow = c(2, 1))
Acf(d_mevsim, lag.max = 42, ylim = c(-1, 1), lwd = 3,
    main = "ACF - Sadece Mevsimsel Fark Alinmis Seri (D=1)", col = "darkblue")
Pacf(d_mevsim, lag.max = 42, ylim = c(-1, 1), lwd = 3,
     main = "PACF - Sadece Mevsimsel Fark Alinmis Seri (D=1)", col = "darkred")
par(mfrow = c(1, 1))

# Adim 2: Trend ve mevsimsel fark (d = 1, D = 1)
d_final <- diff(d_mevsim, differences = 1)

par(mfrow = c(2, 1))
Acf(d_final, lag.max = 48, ylim = c(-1, 1), lwd = 3,
    main = "ACF - Trend ve Mevsimsel Fark Alinmis Seri (d=1, D=1)", col = "darkblue")
Pacf(d_final, lag.max = 48, ylim = c(-1, 1), lwd = 3,
     main = "PACF - Trend ve Mevsimsel Fark Alinmis Seri (d=1, D=1)", col = "darkred")
par(mfrow = c(1, 1))

# ------------------------------------------------------------------------------
# 4. AYRISTIRMA MODELLERI 
# ------------------------------------------------------------------------------
ets2_ma <- ma(ets2_ts, order = 12, centre = TRUE)

# 4.1 Toplamsal Ayristirma Yontemi (Z_t = T_t + M_t + e_t)
Mevsim_top <- ets2_ts - ets2_ma
ay_ort_top <- as.numeric(tapply(Mevsim_top, cycle(ets2_ts), mean, na.rm = TRUE))
endeks_top <- ay_ort_top - mean(ay_ort_top)

indeks_top <- ts(rep(endeks_top, length.out = n), start = c(2013, 1), frequency = 12)
trenthata_top <- ets2_ts - indeks_top
model_top <- tslm(trenthata_top ~ trend)
print(summary(model_top))

tahmin_top <- indeks_top + fitted(model_top)
hata_top <- ets2_ts - tahmin_top
print(accuracy(tahmin_top, ets2_ts))

ylim_top <- range(c(as.numeric(ets2_ts), as.numeric(tahmin_top)), na.rm = TRUE)
plot(ets2_ts, col = "darkblue", lwd = 2, ylim = ylim_top,
     main = "Toplamsal Ayristirma Modeli: Gercek Seri ve Tahmin Uyumu",
     xlab = "Yil", ylab = "Ortalama Oyuncu Sayisi")
lines(tahmin_top, col = "red", lty = 2, lwd = 2)
legend("topleft", legend = c("Gercek Veri", "Toplamsal Tahmin"),
       col = c("darkblue", "red"), lty = c(1, 2), lwd = 2, cex = 0.8)

par(mfrow = c(2, 1))
Acf(hata_top, main = "Toplamsal Ayristirma - Hata ACF", lag.max = 42, ylim = c(-1, 1), lwd = 3)
Pacf(hata_top, main = "Toplamsal Ayristirma - Hata PACF", lag.max = 42, ylim = c(-1, 1), lwd = 3)
par(mfrow = c(1, 1))
print(Box.test(hata_top, lag = 42, type = "Ljung-Box"))

# 4.2 Carpimsal Ayristirma Yontemi (Z_t = T_t * M_t + e_t)
Mevsim_carp <- ets2_ts / ets2_ma
ay_ort_carp <- as.numeric(tapply(Mevsim_carp, cycle(ets2_ts), mean, na.rm = TRUE))
endeks_carp <- ay_ort_carp / mean(ay_ort_carp)

indeks_carp <- ts(rep(endeks_carp, length.out = n), start = c(2013, 1), frequency = 12)
trenthata_carp <- ets2_ts / indeks_carp
model_carp <- tslm(trenthata_carp ~ trend)
print(summary(model_carp))

tahmin_carp <- indeks_carp * fitted(model_carp)
hata_carp <- ets2_ts - tahmin_carp
print(accuracy(tahmin_carp, ets2_ts))

ylim_carp <- range(c(as.numeric(ets2_ts), as.numeric(tahmin_carp)), na.rm = TRUE)
plot(ets2_ts, col = "darkblue", lwd = 2, ylim = ylim_carp,
     main = "Carpimsal Ayristirma Modeli: Gercek Seri ve Tahmin Uyumu",
     xlab = "Yil", ylab = "Ortalama Oyuncu Sayisi")
lines(tahmin_carp, col = "red", lty = 2, lwd = 2)
legend("topleft", legend = c("Gercek Veri", "Carpimsal Tahmin"),
       col = c("darkblue", "red"), lty = c(1, 2), lwd = 2, cex = 0.8)

par(mfrow = c(2, 1))
Acf(hata_carp, main = "Carpimsal Ayristirma - Hata ACF", lag.max = 42, ylim = c(-1, 1), lwd = 3)
Pacf(hata_carp, main = "Carpimsal Ayristirma - Hata PACF", lag.max = 42, ylim = c(-1, 1), lwd = 3)
par(mfrow = c(1, 1))
print(Box.test(hata_carp, lag = 42, type = "Ljung-Box"))

# ------------------------------------------------------------------------------
# 5. MEVSIMSEL REGRESYON YONTEMI (HARMONIK REGRESYON)
# ------------------------------------------------------------------------------
y_num <- as.numeric(ets2_ts)
t_idx <- 1:n

# 5.1 Toplamsal Regresyon Modeli
sin1 <- sin(2 * pi * t_idx / 12); cos1 <- cos(2 * pi * t_idx / 12)
sin2 <- sin(2 * pi * 2 * t_idx / 12); cos2 <- cos(2 * pi * 2 * t_idx / 12)
sin3 <- sin(2 * pi * 3 * t_idx / 12); cos3 <- cos(2 * pi * 3 * t_idx / 12)

reg_top1 <- lm(y_num ~ t_idx + sin1 + cos1)
print(summary(reg_top1))

reg_top2 <- lm(y_num ~ t_idx + sin1 + cos1 + sin2 + cos2)
print(summary(reg_top2))

reg_top3 <- lm(y_num ~ t_idx + sin1 + cos1 + sin2 + cos2 + sin3 + cos3)
print(summary(reg_top3))

# sin3 anlamsiz (p = 0.3229) oldugundan cikarilir -> Melez Toplamsal Model
reg_top_melez <- lm(y_num ~ t_idx + sin1 + cos1 + sin2 + cos2 + cos3)
print(summary(reg_top_melez))
cat("Toplamsal Melez MAE:", round(mean(abs(resid(reg_top_melez))), 2), "\n")
print(dwtest(reg_top_melez))
print(Box.test(resid(reg_top_melez), lag = 42, type = "Ljung-Box"))

sinir_top <- predict(reg_top_melez, interval = "confidence", level = 0.95)
sinir_top_ts <- ts(sinir_top, start = start(ets2_ts), frequency = frequency(ets2_ts))
min_y <- min(c(y_num, as.numeric(sinir_top_ts[, 2])))
max_y <- max(c(y_num, as.numeric(sinir_top_ts[, 3])))

plot(ets2_ts, xlab = "Yil", ylab = "Ortalama Oyuncu Sayisi",
     main = "Toplamsal Regresyon En Iyi Model (t, sin1, cos1, sin2, cos2, cos3) ve %95 GA",
     type = "l", lty = 3, col = "red", lwd = 2, ylim = c(min_y, max_y))
lines(sinir_top_ts[, 2], type = "l", lty = 1, col = "blue", lwd = 2)
lines(sinir_top_ts[, 3], type = "l", lty = 1, col = "forestgreen", lwd = 2)
legend("topleft", c("Gercek Veri", "Alt Sinir", "Ust Sinir"),
       col = c("red", "blue", "forestgreen"), lty = c(3, 1, 1), lwd = 2, cex = 0.8)

Acf(resid(reg_top_melez), lag.max = 42, ylim = c(-1, 1), lwd = 3,
    main = "Toplamsal Mevsimsel Regresyon - Hata ACF", col = "darkblue")

# 5.2 Carpimsal Regresyon Modeli
s1 <- t_idx * sin1; c1 <- t_idx * cos1
s2 <- t_idx * sin2; c2 <- t_idx * cos2
s3 <- t_idx * sin3; c3 <- t_idx * cos3

reg_carp1 <- lm(y_num ~ t_idx + s1 + c1)
print(summary(reg_carp1))

reg_carp2 <- lm(y_num ~ t_idx + s1 + c1 + s2 + c2)
print(summary(reg_carp2))

reg_carp3 <- lm(y_num ~ t_idx + s1 + c1 + s2 + c2 + s3 + c3)
print(summary(reg_carp3))

# s3 anlamsiz (p = 0.4716) oldugundan cikarilir -> Melez Carpimsal Model
reg_carp_melez <- lm(y_num ~ t_idx + s1 + c1 + s2 + c2 + c3)
print(summary(reg_carp_melez))
cat("Carpimsal Melez MAE:", round(mean(abs(resid(reg_carp_melez))), 2), "\n")
print(dwtest(reg_carp_melez))
print(Box.test(resid(reg_carp_melez), lag = 42, type = "Ljung-Box"))

sinir_carp <- predict(reg_carp_melez, interval = "confidence", level = 0.95)
sinir_carp_ts <- ts(sinir_carp, start = start(ets2_ts), frequency = frequency(ets2_ts))
min_y2 <- min(c(y_num, as.numeric(sinir_carp_ts[, 2])))
max_y2 <- max(c(y_num, as.numeric(sinir_carp_ts[, 3])))

plot(ets2_ts, xlab = "Yil", ylab = "Ortalama Oyuncu Sayisi",
     main = "Carpimsal Regresyon En Iyi Model (t, s1, c1, s2, c2, c3) ve %95 GA",
     type = "l", lty = 3, col = "red", lwd = 2, ylim = c(min_y2, max_y2))
lines(sinir_carp_ts[, 2], type = "l", lty = 1, col = "blue", lwd = 2)
lines(sinir_carp_ts[, 3], type = "l", lty = 1, col = "forestgreen", lwd = 2)
legend("topleft", c("Gercek Veri", "Alt Sinir", "Ust Sinir"),
       col = c("red", "blue", "forestgreen"), lty = c(3, 1, 1), lwd = 2, cex = 0.8)

Acf(resid(reg_carp_melez), lag.max = 42, ylim = c(-1, 1), lwd = 3,
    main = "Carpimsal Mevsimsel Regresyon - Hata ACF", col = "darkblue")

# ------------------------------------------------------------------------------
# 6. USTEL DUZLESTIRME YONTEMI (WINTERS)
# ------------------------------------------------------------------------------
# 6.1 Toplamsal Winters Yontemi: ETS(A,A,A)
Winters1 <- ets(ets2_ts, model = "AAA", damped = FALSE)
print(summary(Winters1))
tahmin_w1 <- fitted(Winters1)
hata_w1 <- residuals(Winters1)

ylim_w1 <- range(c(as.numeric(ets2_ts), as.numeric(tahmin_w1)), na.rm = TRUE)
plot(ets2_ts, xlab = "Yil", ylab = "Ortalama Oyuncu Sayisi", ylim = ylim_w1,
     main = "Toplamsal Winters Yontemi ETS(A,A,A): Gercek ve Tahmin",
     lty = 1, col = "darkblue", lwd = 2)
lines(tahmin_w1, lty = 2, col = "red", lwd = 2)
legend("topleft", legend = c("Orijinal Seri", "Toplamsal Winters Tahmin"),
       col = c("darkblue", "red"), lty = c(1, 2), lwd = 2, cex = 0.8)

par(mfrow = c(2, 1))
Acf(hata_w1, main = "Toplamsal Winters - Hata ACF", lag.max = 42, ylim = c(-1, 1), lwd = 3)
Pacf(hata_w1, main = "Toplamsal Winters - Hata PACF", lag.max = 42, ylim = c(-1, 1), lwd = 3)
par(mfrow = c(1, 1))
print(Box.test(hata_w1, lag = 42, type = "Ljung-Box"))

# 6.2 Carpimsal Winters Yontemi: ETS(M,A,M)
Winters2 <- ets(ets2_ts, model = "MAM", damped = FALSE)
print(summary(Winters2))
tahmin_w2 <- fitted(Winters2)
hata_w2 <- residuals(Winters2)

ylim_w2 <- range(c(as.numeric(ets2_ts), as.numeric(tahmin_w2)), na.rm = TRUE)
plot(ets2_ts, xlab = "Yil", ylab = "Ortalama Oyuncu Sayisi", ylim = ylim_w2,
     main = "Carpimsal Winters Yontemi ETS(M,A,M): Gercek ve Tahmin",
     lty = 1, col = "darkblue", lwd = 2)
lines(tahmin_w2, lty = 2, col = "red", lwd = 2)
legend("topleft", legend = c("Orijinal Seri", "Carpimsal Winters Tahmin"),
       col = c("darkblue", "red"), lty = c(1, 2), lwd = 2, cex = 0.8)

par(mfrow = c(2, 1))
Acf(hata_w2, main = "Carpimsal Winters - Hata ACF", lag.max = 42, ylim = c(-1, 1), lwd = 3)
Pacf(hata_w2, main = "Carpimsal Winters - Hata PACF", lag.max = 42, ylim = c(-1, 1), lwd = 3)
par(mfrow = c(1, 1))
print(Box.test(hata_w2, lag = 42, type = "Ljung-Box"))

# ------------------------------------------------------------------------------
# 7. BOX-JENKINS YONTEMI (ADIM ADIM SARIMA MODELLEME VE BIC KARSILASTIRMASI)
# ------------------------------------------------------------------------------
# Not: Tutumluluk (parsimony) ilkesi geregi dereceler kucukten buyuge denenir;
# bir derece anlamsiz ciktiginda ayni bilesenin daha yuksek derecesine gecilmez.

# Aday 1: ARIMA(0,1,1)(0,1,1)[12]
arima1 <- Arima(ets2_ts, order = c(0, 1, 1), seasonal = c(0, 1, 1), include.constant = FALSE)
print(coeftest(arima1)); print(summary(arima1))

# Aday 2: ARIMA(1,1,1)(0,1,1)[12]
arima2 <- Arima(ets2_ts, order = c(1, 1, 1), seasonal = c(0, 1, 1), include.constant = FALSE)
print(coeftest(arima2)); print(summary(arima2))

# Aday 3: ARIMA(2,1,1)(0,1,1)[12] (ar2 anlamsiz -> p=3 denenmez)
arima3 <- Arima(ets2_ts, order = c(2, 1, 1), seasonal = c(0, 1, 1), include.constant = FALSE)
print(coeftest(arima3)); print(summary(arima3))

# Aday 4: ARIMA(0,1,2)(0,1,1)[12]
arima4 <- Arima(ets2_ts, order = c(0, 1, 2), seasonal = c(0, 1, 1), include.constant = FALSE)
print(coeftest(arima4)); print(summary(arima4))

# Aday 5: ARIMA(1,1,1)(1,1,0)[12]
arima5 <- Arima(ets2_ts, order = c(1, 1, 1), seasonal = c(1, 1, 0), include.constant = FALSE)
print(coeftest(arima5)); print(summary(arima5))

# Aday 6: ARIMA(1,1,1)(2,1,0)[12] -> EN DUSUK BIC (1826.94) VE AIC (1813.86)
arima6 <- Arima(ets2_ts, order = c(1, 1, 1), seasonal = c(2, 1, 0), include.constant = FALSE)
print(coeftest(arima6)); print(summary(arima6))

# Aday 7: ARIMA(0,1,2)(2,1,0)[12]
arima7 <- Arima(ets2_ts, order = c(0, 1, 2), seasonal = c(2, 1, 0), include.constant = FALSE)
print(coeftest(arima7)); print(summary(arima7))

# Aday 8: ARIMA(1,1,1)(1,1,1)[12]
arima8 <- Arima(ets2_ts, order = c(1, 1, 1), seasonal = c(1, 1, 1), include.constant = FALSE)
print(coeftest(arima8)); print(summary(arima8))

# Aday 9: ARIMA(0,1,2)(1,1,1)[12]
arima9 <- Arima(ets2_ts, order = c(0, 1, 2), seasonal = c(1, 1, 1), include.constant = FALSE)
print(coeftest(arima9)); print(summary(arima9))

# Aday 10: ARIMA(0,1,1)(0,1,2)[12]
arima10 <- Arima(ets2_ts, order = c(0, 1, 1), seasonal = c(0, 1, 2), include.constant = FALSE)
print(coeftest(arima10)); print(summary(arima10))

# Aday 11: ARIMA(1,1,1)(0,1,2)[12] (sma1/sma2 anlamsiz -> Q=3 denenmez)
arima11 <- Arima(ets2_ts, order = c(1, 1, 1), seasonal = c(0, 1, 2), include.constant = FALSE)
print(coeftest(arima11)); print(summary(arima11))

# Aday 12: ARIMA(0,1,1)(1,1,1)[12]
arima12 <- Arima(ets2_ts, order = c(0, 1, 1), seasonal = c(1, 1, 1), include.constant = FALSE)
print(coeftest(arima12)); print(summary(arima12))

# Aday 13: ARIMA(1,1,0)(0,1,2)[12]
arima13 <- Arima(ets2_ts, order = c(1, 1, 0), seasonal = c(0, 1, 2), include.constant = FALSE)
print(coeftest(arima13)); print(summary(arima13))

# Aday 14: ARIMA(0,1,1)(2,1,0)[12]
arima14 <- Arima(ets2_ts, order = c(0, 1, 1), seasonal = c(2, 1, 0), include.constant = FALSE)
print(coeftest(arima14)); print(summary(arima14))

# Capraz Kontrol: auto.arima()
dnm_auto <- auto.arima(ets2_ts, trace = TRUE)
print(summary(dnm_auto))
if (length(coef(dnm_auto)) > 0) print(coeftest(dnm_auto))

# ------------------------------------------------------------------------------
# 7.1 EN UYGUN MODELIN SECIMI: ARIMA(1,1,1)(2,1,0)[12] (En Dusuk BIC = 1826.94)
# ------------------------------------------------------------------------------
en_iyi_model <- arima6
tahmin_sarima <- fitted(en_iyi_model)
hata_sarima <- residuals(en_iyi_model)

ylim_s <- range(c(as.numeric(ets2_ts), as.numeric(tahmin_sarima)), na.rm = TRUE)
plot(ets2_ts, xlab = "Yil", ylab = "Ortalama Oyuncu Sayisi", ylim = ylim_s,
     main = "ARIMA(1,1,1)(2,1,0)[12]: Gercek Seri ve Tahmin Uyumu",
     lty = 1, col = "darkblue", lwd = 2)
lines(tahmin_sarima, lty = 2, col = "red", lwd = 2)
legend("topleft", legend = c("Orijinal Seri", "SARIMA Tahmin"),
       col = c("darkblue", "red"), lty = c(1, 2), lwd = 2, cex = 0.8)

# En iyi SARIMA modeli icin %95 guven araligi grafigi (Alt Sinir - Ust Sinir)
s_hata <- sqrt(en_iyi_model$sigma2)
alt_sinir <- tahmin_sarima - 1.96 * s_hata
ust_sinir <- tahmin_sarima + 1.96 * s_hata
ylim_ga <- range(c(as.numeric(ets2_ts), as.numeric(alt_sinir), as.numeric(ust_sinir)), na.rm = TRUE)

plot(ets2_ts, xlab = "Yil", ylab = "Ortalama Oyuncu Sayisi", ylim = ylim_ga,
     main = "ARIMA(1,1,1)(2,1,0)[12]: Gercek Seri ve %95 Guven Araligi",
     lty = 3, col = "red", lwd = 2)
lines(alt_sinir, lty = 1, col = "blue", lwd = 1.5)
lines(ust_sinir, lty = 1, col = "forestgreen", lwd = 1.5)
legend("topleft", legend = c("Gercek Veri", "Alt Sinir (%95)", "Ust Sinir (%95)"),
       col = c("red", "blue", "forestgreen"), lty = c(3, 1, 1), lwd = 2, cex = 0.8)

# Hata varsayimi (Akgurultu kontrolu)
par(mfrow = c(2, 1))
Acf(hata_sarima, main = "ARIMA(1,1,1)(2,1,0)[12] - Hata ACF", lag.max = 42, ylim = c(-1, 1), lwd = 3)
Pacf(hata_sarima, main = "ARIMA(1,1,1)(2,1,0)[12] - Hata PACF", lag.max = 42, ylim = c(-1, 1), lwd = 3)
par(mfrow = c(1, 1))
print(Box.test(hata_sarima, lag = 24, fitdf = 4, type = "Ljung-Box"))
print(Box.test(hata_sarima, lag = 42, fitdf = 4, type = "Ljung-Box"))
checkresiduals(en_iyi_model, lag = 42)

# ------------------------------------------------------------------------------
# 7.2 ONGORU (GELECEK 12 AY: TEMMUZ 2022 - HAZIRAN 2023)
# ------------------------------------------------------------------------------
ongoru <- forecast(en_iyi_model, h = 12)
print(ongoru)
plot(ongoru,
     main = "ARIMA(1,1,1)(2,1,0)[12] Modelinden 12 Aylik Ongoru",
     xlab = "Yil", ylab = "Ortalama Oyuncu Sayisi")
