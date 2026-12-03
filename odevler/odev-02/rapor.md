# Ödev 2 Raporu

**Ad Soyad:** Berk Polat  
**Öğrenci No:** 202607131015  
**Program:** Yapay Zekâ Operatörlüğü  
**Ödev:** 2 — JOIN, ERD ve Normalizasyon  
**Veritabanı:** robot_fleet  
**PR bağlantısı:** (PR açıldıktan sonra eklenecek)

## 1. Fan-out

4. soruda INNER JOIN sonucu batarya toplamı **700**, JOIN kullanmadan ve yalnızca görevi bulunan robotları EXISTS ile seçerek hesaplanan toplam **262** olur. JOIN, robotun batarya değerini her görev satırında yeniden gösterdiği için toplamı şişirir: Atlas-01, Kartal-01 ve Kartal-03 üçer kez; Mars-01 ve Mars-02 ikişer kez sayılır. Bu hata gerçek bir filo raporunda toplam batarya kapasitesinin olduğundan yüksek görünmesine ve yanlış şarj/enerji planlaması yapılmasına yol açar.

## 2. En zor tasarım kararı

En çok düşündüğüm karar, resmî yıllık istatistikleri güvenlik olaylarıyla aynı tabloda tutup tutmamaktı. Tek tabloda tutmak daha kolay görünse de resmî veri ülke düzeyinde yıllık toplam, simülasyon verisi ise cihaz ve zaman düzeyinde olay kayıtlarıdır. Ayrıntı düzeyleri ve ölçü birimleri farklı olduğu için ayrı OFFICIAL_STATISTICS tablosunu seçtim ve DATA_SOURCES üzerinden ilişkilendirdim. Böylece iki veri türünü yanlışlıkla aynı olaymış gibi karşılaştırmıyorum.

## Yapay zekâ kullanım beyanı

ChatGPT'yi SQL sorgularının taslağını gözden geçirmek, JOIN ve fan-out mantığını açıklamak, ERD ilişkilerini ve normalizasyon notlarını düzenlemek için kullandım. Sorguların beklenen sonuçlarını öğretmenin sağladığı robot_fleet.sql dosyasındaki kayıtlarla elle karşılaştırdım. PostgreSQL çalıştırma çıktısını bu ortamda alamadığım için rapordaki sonuçlar veri dosyasından hesaplanan beklenen sonuçlardır; teslim etmeden önce kendi psql ortamımda çalıştırıp doğrulamam gerekir.
