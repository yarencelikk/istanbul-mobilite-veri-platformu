-- Oturum 6 | Ödev: bir hafta önceyle karşılaştırma
-- Bu dosyayı siz dolduruyorsunuz. Çalıştırma, terminalde depo kökünden:
--   bash oturumlar/06/spark.sh -f spark/kopru_haftalik.sql
-- Dosya kendi başına çalışır: ikinci kez çalıştığında aynı tabloyu verir.

-- Adım 1. lake.gold.kopru_haftalik tablosu
-- Kaynak: lake.gold.kopru_saatlik. Her köprü, gün ve saat için bir satır. Kolonlar:
--   kopru, tarih, saat, ort_arac  kaynak tablodaki gibi
--   gecen_hafta                   aynı köprüde, 7 gün önce, aynı saatteki ort_arac
--   fark                          ort_arac - gecen_hafta, bir ondalıkla
-- 7 gün önceki satırı olmayan satırlar tabloya girmez.
CREATE OR REPLACE TABLE lake.gold.kopru_haftalik
USING iceberg
AS
SELECT b.kopru, b.tarih, b.saat, b.ort_arac,
       g.ort_arac AS gecen_hafta,
       round(b.ort_arac - g.ort_arac, 1) AS fark
FROM lake.gold.kopru_saatlik b
JOIN lake.gold.kopru_saatlik g
  ON b.kopru = g.kopru
 AND b.saat = g.saat
 AND g.tarih = date_sub(b.tarih, 7);

-- Adım 2. Bakım ekibinin sorusu: gece 03.00'te trafiği haftadan haftaya en çok oynayan köprü
-- Her köprü için saat 3 satırlarında fark'ın mutlak değerinin ortalaması (abs), büyükten küçüğe.
SELECT kopru, round(avg(abs(fark)), 1) AS ort_oynama
FROM lake.gold.kopru_haftalik
WHERE saat = 3
GROUP BY kopru
ORDER BY ort_oynama DESC;

-- Performans notu. Her sorunun altındaki Cevap satırını doldurun; satırlar -- ile başlar.
-- 1. Spark Adım 1'deki join için hangi stratejiyi seçti? Planın hangi satırında gördünüz, neden bu stratejiyi seçti?
-- Cevap: BroadcastHashJoin. EXPLAIN çıktısında "BroadcastHashJoin [kopru, saat, date_sub(tarih, 7)] ... BuildRight"
-- satırında ve altındaki BroadcastExchange adımında görüldü. kopru_saatlik tablosu tek dosya ve 207 KB;
-- 10 MB'lık broadcast eşiğinin çok altında. Spark tablonun bir kopyasını her göreve gönderdi,
-- planda join öncesi shuffle (Exchange) ve sıralama (Sort) yok.
-- 2. lake.gold.kopru_haftalik kaç dosyadan oluşuyor? Bu tabloya partition ekler miydiniz? Neden?
-- Cevap: Tablo 1 dosyadan oluşuyor (260,8 KB). Partition eklemezdim. Tablonun tamamı tek, küçük bir dosya;
-- sorgu zaten tek dosya açıyor, atlanacak dosya yok. Uygulama 4'teki günlük partition her gün için ayrı bir
-- klasör ve dosya açar; yaklaşık 360 dosyanın her biri 1 KB civarında olur. Her dosyayı açmanın sabit maliyeti
-- okunan veriden büyük olur, okuma ve metadata yavaşlar (küçük dosya sorunu). Partition, her klasörde
-- yüzlerce MB veri olduğunda kazandırır.
-- 3. Adım 2'nin sonucuna göre bakım ekibi geçen haftanın gece trafiğine hangi köprüde en az güvenebilir?
-- Cevap: Yavuz Sultan Selim Köprüsü. Saat 03:00'te trafiği haftadan haftaya ortalama 13,1 araç oynuyor;
-- ikinci sıradaki Haliç'in (7,2) yaklaşık iki katı. En az oynayan Galata Köprüsü (4,5); orada geçen haftanın
-- gece trafiğine en çok güvenilebilir.