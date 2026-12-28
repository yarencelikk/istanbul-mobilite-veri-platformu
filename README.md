# İstanbul Mobilite Veri Platformu

[![Yayın](https://github.com/yarencelikk/istanbul-mobilite-veri-platformu/actions/workflows/yayin.yml/badge.svg)](https://github.com/yarencelikk/istanbul-mobilite-veri-platformu/actions/workflows/yayin.yml)

İstanbul'un her gün milyonlarca yolculuğunu takip edip hangi hattın ne zaman nefes aldığını herkesin görebileceği bir panele taşıyor.

**Canlı panel:** https://yarencelikk.github.io/istanbul-mobilite-veri-platformu/

Hazırlayan: [Yaren Çelik](https://www.linkedin.com/in/emine-yaren-celik-815802296), Bilgisayar Mühendisi

## Neler Var

- Ocak-Mart 2024'ün 644.870.949 yolculuğu ve 2024'ün 19.080.773 trafik ölçümü: hat hat, istasyon istasyon, köprü köprü, saat saat.
- Herkesin kullanabileceği bir panel: hattınızı ya da köprünüzü seçip sakin saatini bulabilir, veri setlerini indirebilirsiniz.
- Gece zinciri: o gecenin verisini alıyor, sınıyor, raporları kuruyor ve paneli yeniden yazıyor. Yedi gecenin kaydıyla çalıştırıldı.
- Panelin tablolarında 17 test. Dosyalardaki yolculuk sayısı ile paneldeki sayı tutmazsa panel yayına çıkmıyor.
- Zincir durunca telefona gelen uyarı ve ne yapılacağını yazan bir [runbook](RUNBOOK.md).

## Mimari

```mermaid
flowchart LR
    A["Aylık dosyalar<br>toplu ulaşım, trafik"] --> B[("Bronze<br>geldiği gibi")]
    G1["Gece gelen veri<br>API ve üç dosya"] --> B
    B --> K{"Kalite<br>sayılar tutuyor mu?"}
    K --> S[("Silver<br>temiz, tekil")]
    S --> G[("Gold<br>sorulara hazır")]
    G --> D{"Denetim<br>testler, GitHub Actions"}
    D --> W["Canlı panel<br>GitHub Pages"]
    K -. "sayı tutmazsa" .-> U["Telegram uyarısı<br>ve runbook"]
```

Tabloların tek tek yolu panelin [Nasıl Yapıldı](https://yarencelikk.github.io/istanbul-mobilite-veri-platformu/nasil.html#mimari) sayfasında.

| Katman | Araç |
|---|---|
| Depolama | Apache Iceberg tabloları, Apache Polaris kataloğu |
| İşleme | DuckDB, dbt, Apache Spark |
| Orkestrasyon | Apache Airflow 3 |
| Denetim ve yayın | dbt testleri, GitHub Actions, GitHub Pages |

## Beni En Çok Uğraştıran

Ocak ve Şubat'ta iki gün kaynakta iki kez gelmişti ve o günlerin yolculuğu iki katı görünüyordu. Tekrar eden satırları silmek gerçek yolculukları da siliyordu; bunun yerine yalnızca o iki günün sayısını ikiye bölerek düzelttim.

## Verdiğim Bir Karar

Köprü raporunu günlere bölmeden tek dosyada tuttum, çünkü tablo küçüktü ve günlük bölmek binlerce küçük dosya oluşturup sorguları yavaşlatırdı.

## Nereden Başlanır

| Dosya | İçerik |
|---|---|
| [panel/dbt/models](panel/dbt/models) | Panelin tabloları |
| [panel/dbt/tests](panel/dbt/tests) | Testler: yolculuk kayboldu mu, bir gün iki kez mi yüklendi? |
| [dags/platform.py](dags/platform.py) | Gece zincirinin bütünü |
| [panel/site](panel/site) | Panelin sayfaları |
| [.github/workflows/yayin.yml](.github/workflows/yayin.yml) | Denetim ve yayın hattı |
| [lab/KURULUM.md](lab/KURULUM.md) | Ortamın kurulması |

## Veri Ve Lisans

Kaynak: İstanbul Büyükşehir Belediyesi Açık Veri Portalı (data.ibb.gov.tr), İBB Açık Veri Lisansı. Veri eğitim için yeniden düzenlendi.

Bu platform Tech Istanbul Data Engineering Bootcamp'in bitirme projesi olarak kuruldu.
