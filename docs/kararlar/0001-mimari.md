# 0001 Mimari: batch, streaming ve tablo formatı

Durum: Önerildi
Tarih: 23 Kasım 2026

## Bağlam
İki ihtiyacımız var:
- Aylık hat raporu: ayda bir hazırlanır, acelesi yok.
- Durak yoğunluğu: en fazla 5 dakika gecikmeli olmalı.
Verimizi hem DuckDB hem Spark kullanacak.

## Karar
Aylık dosyalar batch olarak bronze, silver ve gold katmanlarından geçer.
Geçiş olayları Kafka ve Spark Streaming ile aynı kataloğa yazılır.
Tablo formatı Iceberg, katalog Polaris.

## Gerekçe
- Aylık rapor bir gün gecikmeyi kabul eder.
- Durak yoğunluğu en geç 5 dakikada güncellenir.
- DuckDB ve Spark aynı tabloları okur ve yazar.

## Sonuçlar
- Artı: Tek veri kopyası, iki ihtiyaç da karşılanır.
- Eksi: Anlık işleme çok küçük dosya üretir, arada birleştirmek gerekir.

## Elenen seçenek
- Düz Parquet klasörü: Yazma sırasında okunursa yarım veri görülebilir,
  eski hale dönülemez.
