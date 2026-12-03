-- Ödev 2, Bölüm 1: Filo soruları
-- Ad Soyad: Berk Polat
-- Veritabanı: robot_fleet
-- Not: Yorumlardaki sayılar, ders reposundaki robot_fleet.sql kayıtlarından
-- beklenen sonuçlardır. Teslimden önce psql çıktısıyla karşılaştırıp doğrula.

-- Soru 1: Her robotun adı, operatör adı ve operatör telefonu (INNER JOIN)
SELECT
    r.name AS robot_adi,
    o.operator_name AS operator_adi,
    o.phone AS operator_telefonu
FROM robots AS r
INNER JOIN operators AS o
    ON r.operator_name = o.operator_name
ORDER BY r.id;

-- Yorum: Beklenen sonuç 9 satırdır; operatörü NULL olan Mars-03 eşleşme bulamadığı için listede yer almaz.


-- Soru 2: Aynı liste, bütün robotlar görünsün (LEFT JOIN)
SELECT
    r.name AS robot_adi,
    o.operator_name AS operator_adi,
    o.phone AS operator_telefonu
FROM robots AS r
LEFT JOIN operators AS o
    ON r.operator_name = o.operator_name
ORDER BY r.id;

-- Yorum: Beklenen sonuç 10 satırdır; Mars-03 de görünür, ancak operatör adı ve telefonu NULL olur.


-- Soru 3: Hiç görev almamış robotların adı ve modeli
SELECT
    r.name AS robot_adi,
    r.model AS robot_modeli
FROM robots AS r
LEFT JOIN missions AS m
    ON r.id = m.robot_id
WHERE m.id IS NULL
ORDER BY r.id;

-- Yorum: Beklenen sonuç 4 satırdır; Kartal-02, Atlas-03, Mars-03 ve Kartal-04 için görev kaydı yoktur.


-- Soru 4a: JOIN ile hesaplanan toplam batarya (görevi olan robotlar)
SELECT
    SUM(r.battery_level) AS join_ile_batarya_toplami
FROM robots AS r
INNER JOIN missions AS m
    ON r.id = m.robot_id;

-- Soru 4b: JOIN kullanmadan doğru toplam
SELECT
    SUM(r.battery_level) AS dogru_batarya_toplami
FROM robots AS r
WHERE EXISTS (
    SELECT 1
    FROM missions AS m
    WHERE m.robot_id = r.id
);

-- Yorum: Beklenen JOIN toplamı 700, doğru toplam 262'dir; JOIN robot bataryasını görev sayısı kadar
-- tekrar toplar. Atlas-01, Kartal-01 ve Kartal-03 üçer; Mars-01 ve Mars-02 ikişer kez sayılır.


-- Soru 5: Robot başına görev sayısı; count(*) ve count(m.id) yan yana
SELECT
    r.name AS robot_adi,
    COUNT(*) AS count_yildiz,
    COUNT(m.id) AS count_m_id
FROM robots AS r
LEFT JOIN missions AS m
    ON r.id = m.robot_id
GROUP BY r.id, r.name
ORDER BY r.id;

-- Yorum: Beklenen sonuç 10 satırdır; görevi olmayan Kartal-02, Atlas-03, Mars-03 ve Kartal-04
-- için COUNT(*) 1, COUNT(m.id) 0 döndürür; çünkü LEFT JOIN eşleşmeyen robot için de NULL satırı üretir.
